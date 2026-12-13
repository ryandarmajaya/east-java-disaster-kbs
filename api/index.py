import os
import re
import sys
import time
from pathlib import Path

from fastapi import FastAPI, Header, HTTPException, Query, Request
from fastapi.responses import JSONResponse
from neo4j import GraphDatabase
from neo4j.exceptions import DriverError, Neo4jError

PROYEK = Path(__file__).resolve().parent.parent
CYPHER = Path(__file__).resolve().parent / "cypher"


def _muat_env():
    berkas = PROYEK / ".env"
    if berkas.exists():
        for baris in berkas.read_text(encoding="utf-8").splitlines():
            baris = baris.strip()
            if baris and not baris.startswith("#") and "=" in baris:
                k, v = baris.split("=", 1)
                os.environ.setdefault(k.strip(), v.strip())


_muat_env()
_driver = None


def driver():
    global _driver
    if _driver is None:
        if not all(os.environ.get(k) for k in ("NEO4J_URI", "NEO4J_USERNAME", "NEO4J_PASSWORD")):
            raise HTTPException(503, "Kredensial Neo4j belum diatur. Isi NEO4J_URI, NEO4J_USERNAME, "
                                     "dan NEO4J_PASSWORD pada .env atau variabel lingkungan.")
        _driver = GraphDatabase.driver(
            os.environ["NEO4J_URI"],
            auth=(os.environ["NEO4J_USERNAME"], os.environ["NEO4J_PASSWORD"]),
            notifications_min_severity="OFF",
        )
    return _driver


def baca(q, **p):
    with driver().session(database=os.environ.get("NEO4J_DATABASE") or None) as s:
        return s.run(q, **p).data()


def tulis(q, **p):
    with driver().session(database=os.environ.get("NEO4J_DATABASE") or None) as s:
        return s.run(q, **p).consume().counters


def pernyataan(nama):
    teks = (CYPHER / nama).read_text(encoding="utf-8")
    bersih = "\n".join(b for b in teks.splitlines() if not b.lstrip().startswith("//"))
    return [x.strip() for x in bersih.split(";") if x.strip()]


def cek_kunci(kunci):
    harus = os.environ.get("KUNCI_AKSES")
    if harus and kunci != harus:
        raise HTTPException(401, "Kunci akses salah atau belum diisi.")


ATURAN = {
    "R1": dict(
        nama="Kandidat peristiwa lintas wilayah",
        jika="Catatan di dua atau lebih kabupaten/kota memiliki waktu lengkap dan kode jenis yang sama, "
             "serta nilai jumlah kejadian lebih dari 0 dan kurang dari 1.",
        maka="Kelompok catatan tersebut merupakan kandidat satu peristiwa lintas wilayah.",
        prasyarat=[], hasil="kandidat peristiwa",
        hapus=["MATCH (n:KandidatPeristiwa) DETACH DELETE n"],
    ),
    "R2": dict(
        nama="Klaster wilayah terdampak",
        jika="Jenis bencana yang sama tercatat pada minggu yang sama di sekelompok kabupaten/kota yang saling "
             "terhubung melalui fakta bertetangga, dengan jumlah wilayah pada kuartil ketiga ke atas.",
        maka="Kabupaten/kota tersebut membentuk satu klaster wilayah terdampak untuk jenis dan minggu itu.",
        prasyarat=[], hasil="klaster",
        hapus=["MATCH (n:KlasterWilayah) DETACH DELETE n"],
    ),
    "R3": dict(
        nama="Kejadian berdampak besar",
        jika="Catatan memuat korban jiwa, atau rumah rusak berat pada kuartil ketiga ke atas dibandingkan "
             "catatan yang memiliki rumah rusak berat.",
        maka="Kejadian tersebut berdampak besar.",
        prasyarat=[], hasil="kejadian",
        hapus=["MATCH (p:PenandaKejadian {nama: 'Berdampak besar'}) DETACH DELETE p"],
    ),
    "R4": dict(
        nama="Pola berulang musiman",
        jika="Jenis bencana hidrometeorologi tercatat di kabupaten/kota dan musim yang sama pada jumlah tahun "
             "berbeda yang berada pada kuartil ketiga ke atas.",
        maka="Jenis bencana tersebut berpola berulang pada musim itu di wilayah tersebut.",
        prasyarat=[], hasil="pola",
        hapus=["MATCH ()-[r:BERULANG_PADA]->() DELETE r"],
    ),
    "R5": dict(
        nama="Kejadian tidak lazim",
        jika="Kejadian hidrometeorologi basah terjadi pada musim kemarau dengan kondisi kering, atau kejadian "
             "hidrometeorologi kering terjadi pada musim hujan dengan kondisi basah.",
        maka="Kejadian tersebut tidak lazim untuk musim dan kondisi curah hujannya.",
        prasyarat=[], hasil="kejadian",
        hapus=["MATCH (p:PenandaKejadian {nama: 'Tidak lazim'}) DETACH DELETE p"],
    ),
    "R6": dict(
        nama="Wilayah rawan",
        jika="Banyaknya catatan kejadian suatu kelompok hidrometeorologi di kabupaten/kota berada pada "
             "kuartil ketiga ke atas dibandingkan seluruh kabupaten/kota.",
        maka="Kabupaten/kota tersebut rawan terhadap kelompok bencana itu.",
        prasyarat=[], hasil="pasangan wilayah-kelompok",
        hapus=["MATCH ()-[r:RAWAN_TERHADAP]->() DELETE r"],
    ),
    "R7": dict(
        nama="Wilayah berprioritas tinggi",
        jika="Wilayah rawan (R6) memiliki banyaknya catatan kejadian berdampak besar (R3) pada kelompok itu "
             "yang berada pada kuartil ketiga ke atas dibandingkan wilayah rawan lainnya.",
        maka="Wilayah tersebut berprioritas tinggi untuk mitigasi kelompok bencana itu.",
        prasyarat=["R3", "R6"], hasil="wilayah",
        hapus=["MATCH ()-[r:PRIORITAS_UNTUK]->() DELETE r"],
    ),
    "R8": dict(
        nama="Rekomendasi kesiapsiagaan",
        jika="Wilayah berprioritas tinggi (R7) memiliki pola berulang (R4) suatu jenis bencana pada suatu musim.",
        maka="Disarankan kesiapsiagaan terhadap jenis bencana itu menjelang musim tersebut, dan koordinasi "
             "lintas wilayah bila bertetangga dengan wilayah berprioritas tinggi lainnya.",
        prasyarat=["R4", "R7"], hasil="rekomendasi",
        hapus=["MATCH (n:Rekomendasi) DETACH DELETE n"],
    ),
}
URUTAN = list(ATURAN)

JUMLAH_HASIL = """
RETURN COUNT { (:KandidatPeristiwa) } AS R1,
       COUNT { (:KlasterWilayah) } AS R2,
       COUNT { ()-[:DITANDAI {aturan: 'R3'}]->() } AS R3,
       COUNT { ()-[:BERULANG_PADA]->() } AS R4,
       COUNT { ()-[:DITANDAI {aturan: 'R5'}]->() } AS R5,
       COUNT { ()-[:RAWAN_TERHADAP]->() } AS R6,
       COUNT { ()-[:PRIORITAS_UNTUK]->() } AS R7,
       COUNT { (:Rekomendasi) } AS R8
"""

HIDRO = "['Hidrometeorologi basah', 'Hidrometeorologi kering']"

KUERI_HASIL = {
    "R1": """
MATCH (p:KandidatPeristiwa)<-[:ANGGOTA_DARI]-(k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)
WITH p, j, k, w ORDER BY w.nama
WITH p, j, collect({id: k.id, wilayah: w.nama, bobot: k.jumlah}) AS anggota,
     collect(DISTINCT w.nama) AS wilayah
RETURN p.waktu AS waktu, j.nama AS jenis, size(anggota) AS catatan,
       size(wilayah) AS jumlah_wilayah, round(p.total_bobot, 3) AS total_bobot,
       wilayah, anggota
ORDER BY jumlah_wilayah DESC, waktu""",
    "R2": """
MATCH (kl:KlasterWilayah)<-[:ANGGOTA_KLASTER]-(w:Kabupaten)
WITH kl, w ORDER BY w.nama
WITH kl, collect(w.nama) AS wilayah
RETURN kl.jenis AS jenis, kl.minggu AS minggu, kl.ukuran AS ukuran, wilayah
ORDER BY ukuran DESC, minggu""",
    "R3": """
MATCH (k:Kejadian)-[:DITANDAI {aturan: 'R3'}]->(:PenandaKejadian),
      (k)-[:TERJADI_DI]->(w:Kabupaten), (k)-[:BERJENIS]->(j:JenisBencana)
RETURN k.id AS id, k.waktu AS waktu, w.nama AS wilayah, j.nama AS jenis,
       k.meninggal AS meninggal, k.hilang AS hilang,
       k.rumah_rusak_berat AS rumah_rusak_berat
ORDER BY k.meninggal + k.hilang DESC, k.rumah_rusak_berat DESC""",
    "R4": """
MATCH (w:Kabupaten)-[b:BERULANG_PADA]->(j:JenisBencana)-[:TERMASUK]->(g:KelompokBencana)
RETURN w.nama AS wilayah, j.nama AS jenis, b.musim AS musim,
       b.jumlah_tahun AS jumlah_tahun, g.nama AS kelompok
ORDER BY jumlah_tahun DESC, wilayah""",
    "R5": """
MATCH (k:Kejadian)-[:DITANDAI {aturan: 'R5'}]->(:PenandaKejadian),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)-[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim), (k)-[:DALAM_KONDISI]->(s:KondisiCuaca),
      (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
RETURN k.id AS id, k.waktu AS waktu, w.nama AS wilayah, j.nama AS jenis,
       g.nama AS kelompok, m.nama AS musim, s.nama AS kondisi,
       c.hujan_4w AS hujan_4_minggu_mm
ORDER BY waktu DESC""",
    "R6": """
MATCH (w:Kabupaten)-[r:RAWAN_TERHADAP]->(g:KelompokBencana)
RETURN g.nama AS kelompok, w.nama AS wilayah, r.banyak AS banyak_catatan,
       EXISTS { (w)-[:PRIORITAS_UNTUK]->(g) } AS prioritas
ORDER BY kelompok, banyak_catatan DESC""",
    "R7": """
MATCH (w:Kabupaten)-[r:PRIORITAS_UNTUK]->(g:KelompokBencana)
OPTIONAL MATCH (w)-[x:RAWAN_TERHADAP]->(g)
RETURN w.nama AS wilayah, g.nama AS kelompok, x.banyak AS catatan_kelompok,
       r.besar AS catatan_berdampak_besar
ORDER BY catatan_berdampak_besar DESC""",
    "R8": """
MATCH (w:Kabupaten)-[:DIREKOMENDASIKAN]->(r:Rekomendasi)
RETURN w.nama AS wilayah, r.jenis AS jenis, r.musim AS musim,
       r.jumlah_tahun AS jumlah_tahun, r.koordinasi AS koordinasi
ORDER BY wilayah, jumlah_tahun DESC""",
}

KUERI_AMBANG = {
    "R2": """
MATCH (k:Kejadian)-[:BERJENIS]->(j:JenisBencana),
      (k)-[:TERJADI_DI]->(w:Kabupaten), (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
WITH j, c.awal_minggu AS minggu, collect(DISTINCT w) AS wilayah
UNWIND wilayah AS a
CALL apoc.path.subgraphNodes(a, {relationshipFilter: 'BERTETANGGA_DENGAN',
                                 whitelistNodes: wilayah}) YIELD node
WITH j, minggu, a, collect(node) AS komponen
WITH a, komponen, [x IN komponen | x.nama] AS nama
WHERE size(komponen) >= 2
  AND a.nama = reduce(m = nama[0], x IN nama | CASE WHEN x < m THEN x ELSE m END)
RETURN [{nama: 'Ukuran kelompok wilayah terhubung (dari ' + toString(count(*)) + ' kelompok)',
         nilai: percentileCont(size(komponen), 0.75)}] AS ambang""",
    "R3": """
MATCH (k:Kejadian) WHERE k.rumah_rusak_berat > 0
RETURN [{nama: 'Rumah rusak berat', nilai: percentileCont(k.rumah_rusak_berat, 0.75)}] AS ambang""",
    "R4": f"""
MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)-[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim)
WHERE g.nama IN {HIDRO}
WITH w, j, m, count(DISTINCT k.tahun) AS tahun
RETURN [{{nama: 'Jumlah tahun', nilai: percentileCont(tahun, 0.75)}}] AS ambang""",
    "R6": f"""
MATCH (g:KelompokBencana) WHERE g.nama IN {HIDRO}
MATCH (w:Kabupaten)
OPTIONAL MATCH (k:Kejadian)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH g, w, count(k) AS banyak
WITH g, percentileCont(banyak, 0.75) AS q3 ORDER BY g.nama
RETURN collect({{nama: 'Catatan ' + g.nama, nilai: q3}}) AS ambang""",
    "R7": """
MATCH (w:Kabupaten)-[:RAWAN_TERHADAP]->(g:KelompokBencana)
OPTIONAL MATCH (k:Kejadian)-[:DITANDAI]->(:PenandaKejadian {nama: 'Berdampak besar'}),
               (k)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH w, g, count(k) AS besar
RETURN [{nama: 'Catatan berdampak besar pada wilayah rawan',
         nilai: percentileCont(besar, 0.75)}] AS ambang""",
}

app = FastAPI(title="SBP Pola Kejadian Bencana Jawa Timur")

PESAN_PUTUS = "Tidak dapat terhubung ke Neo4j."


@app.exception_handler(DriverError)
async def _galat_koneksi(_: Request, e: DriverError):
    print(f"[neo4j] {type(e).__name__}: {e}", file=sys.stderr)
    return JSONResponse(status_code=503, content={"detail": PESAN_PUTUS})


@app.exception_handler(Neo4jError)
async def _galat_kueri(_: Request, e: Neo4jError):
    print(f"[neo4j] {e.code}: {e.message}", file=sys.stderr)
    return JSONResponse(status_code=500, content={"detail": f"Kueri gagal dijalankan di Neo4j ({e.code})."})


@app.get("/api/status")
def status():
    try:
        graf = baca("""
            CALL () { MATCH (n) RETURN count(n) AS node }
            CALL () { MATCH ()-[r]->() RETURN count(r) AS relasi }
            CALL () { MATCH (n) WHERE n:KandidatPeristiwa OR n:KlasterWilayah
                     OR n:PenandaKejadian OR n:Rekomendasi RETURN count(n) AS node_inferensi }
            CALL () { MATCH ()-[r]->() WHERE r.aturan IS NOT NULL RETURN count(r) AS relasi_inferensi }
            RETURN node, relasi, node_inferensi, relasi_inferensi,
                   COUNT { (:Kejadian) } AS kejadian, COUNT { (:Kabupaten) } AS wilayah,
                   COUNT { (:JenisBencana) } AS jenis, COUNT { (:CuacaMingguan) } AS cuaca_mingguan""")[0]
    except HTTPException:
        raise
    except Exception as e:
        print(f"[neo4j] {type(e).__name__}: {e}", file=sys.stderr)
        raise HTTPException(503, PESAN_PUTUS)
    graf["dikunci"] = bool(os.environ.get("KUNCI_AKSES"))
    return graf


@app.get("/api/aturan")
def daftar_aturan():
    jumlah = baca(JUMLAH_HASIL)[0]
    return [
        dict(kode=k, nama=a["nama"], jika=a["jika"], maka=a["maka"], prasyarat=a["prasyarat"],
             satuan=a["hasil"], jumlah_hasil=jumlah[k],
             kueri=(CYPHER / f"{k}.cypher").read_text(encoding="utf-8"))
        for k, a in ATURAN.items()
    ]


def _kode(kode):
    kode = kode.upper()
    if kode not in ATURAN:
        raise HTTPException(404, f"Aturan {kode} tidak dikenal.")
    return kode


def _jalankan(kode, log):
    mulai = time.time()
    node = relasi = 0
    for q in pernyataan(f"{kode}.cypher"):
        c = tulis(q)
        node += c.nodes_created
        relasi += c.relationships_created
    log.append(dict(kode=kode, node_baru=node, relasi_baru=relasi,
                    detik=round(time.time() - mulai, 2)))


@app.post("/api/aturan/{kode}/jalankan")
def jalankan(kode: str, prasyarat: bool = False, x_kunci_akses: str | None = Header(None)):
    cek_kunci(x_kunci_akses)
    kode = _kode(kode)
    jumlah = baca(JUMLAH_HASIL)[0]
    kurang = []

    def kumpulkan(k):
        for p in ATURAN[k]["prasyarat"]:
            kumpulkan(p)
            if jumlah[p] == 0 and p not in kurang:
                kurang.append(p)

    kumpulkan(kode)
    if kurang and not prasyarat:
        raise HTTPException(409, dict(
            pesan=f"{kode} memakai hasil {', '.join(kurang)} yang belum dijalankan.",
            prasyarat_kurang=kurang))
    log = []
    for k in kurang + [kode]:
        _jalankan(k, log)
    return dict(dijalankan=log, jumlah_hasil=baca(JUMLAH_HASIL)[0])


@app.post("/api/jalankan-semua")
def jalankan_semua(x_kunci_akses: str | None = Header(None)):
    cek_kunci(x_kunci_akses)
    log = []
    for k in URUTAN:
        _jalankan(k, log)
    return dict(dijalankan=log, jumlah_hasil=baca(JUMLAH_HASIL)[0])


def _turunan(kode):
    hasil = []
    for k, a in ATURAN.items():
        if kode in a["prasyarat"]:
            for t in [k] + _turunan(k):
                if t not in hasil:
                    hasil.append(t)
    return hasil


@app.delete("/api/aturan/{kode}/hasil")
def hapus_hasil(kode: str, x_kunci_akses: str | None = Header(None)):
    cek_kunci(x_kunci_akses)
    kode = _kode(kode)
    daftar = [kode] + _turunan(kode)
    for k in daftar:
        for q in ATURAN[k]["hapus"]:
            tulis(q)
    return dict(dihapus=daftar, jumlah_hasil=baca(JUMLAH_HASIL)[0])


@app.delete("/api/hasil")
def hapus_semua(x_kunci_akses: str | None = Header(None)):
    cek_kunci(x_kunci_akses)
    for k in URUTAN:
        for q in ATURAN[k]["hapus"]:
            tulis(q)
    return dict(dihapus=URUTAN, jumlah_hasil=baca(JUMLAH_HASIL)[0])


@app.get("/api/ambang/{kode}")
def ambang(kode: str):
    kode = _kode(kode)
    return baca(KUERI_AMBANG[kode])[0]["ambang"] if kode in KUERI_AMBANG else []


@app.get("/api/hasil/{kode}")
def hasil(kode: str):
    kode = _kode(kode)
    ambang = baca(KUERI_AMBANG[kode])[0]["ambang"] if kode in KUERI_AMBANG else []
    return dict(kode=kode, nama=ATURAN[kode]["nama"], ambang=ambang, baris=baca(KUERI_HASIL[kode]))


@app.get("/api/wilayah")
def daftar_wilayah():
    return baca("""
        MATCH (w:Kabupaten)
        RETURN w.nama AS nama, COUNT { (:Kejadian)-[:TERJADI_DI]->(w) } AS kejadian,
               EXISTS { (w)-[:PRIORITAS_UNTUK]->() } AS prioritas,
               EXISTS { (w)-[:RAWAN_TERHADAP]->() } AS rawan
        ORDER BY nama""")


def _saring_klaster(bulan_awal, bulan_akhir, tahun_awal, tahun_akhir, jenis):
    where, p = _saring_kejadian(bulan_awal, bulan_akhir, None, jenis, tahun_awal=tahun_awal, tahun_akhir=tahun_akhir)
    where = (where.replace("k.tahun", "toInteger(substring(kl.minggu, 0, 4))")
                  .replace("k.bulan", "toInteger(substring(kl.minggu, 5, 2))")
                  .replace("j.nama", "kl.jenis"))
    return where, p


@app.get("/api/wilayah/{nama}")
def telusur_wilayah(nama: str, bulan_awal: int = 1, bulan_akhir: int = 12,
                    tahun_awal: int | None = None, tahun_akhir: int | None = None,
                    jenis: list[str] | None = Query(None)):
    data = baca("""
        MATCH (w:Kabupaten {nama: $nama})
        RETURN w.nama AS nama, w.kode AS kode,
          COUNT { (:Kejadian)-[:TERJADI_DI]->(w) } AS kejadian,
          [(w)-[:BERTETANGGA_DENGAN]->(t) |
             {nama: t.nama, prioritas: EXISTS { (t)-[:PRIORITAS_UNTUK]->() }}] AS tetangga,
          [(w)-[x:RAWAN_TERHADAP]->(g) | {kelompok: g.nama, banyak: x.banyak}] AS rawan,
          [(w)-[y:PRIORITAS_UNTUK]->(g) | {kelompok: g.nama, besar: y.besar}] AS prioritas,
          [(w)-[z:BERULANG_PADA]->(j)-[:TERMASUK]->(g) |
             {jenis: j.nama, kelompok: g.nama, musim: z.musim, tahun: z.jumlah_tahun}] AS pola,
          [(w)-[:DIREKOMENDASIKAN]->(r) |
             {jenis: r.jenis, musim: r.musim, tahun: r.jumlah_tahun, koordinasi: r.koordinasi}] AS rekomendasi,
          COUNT { (w)-[:ANGGOTA_KLASTER]->() } AS klaster,
          COUNT { (k:Kejadian)-[:TERJADI_DI]->(w) WHERE EXISTS { (k)-[:DITANDAI {aturan: 'R3'}]->() } } AS berdampak_besar,
          COUNT { (k:Kejadian)-[:TERJADI_DI]->(w) WHERE EXISTS { (k)-[:DITANDAI {aturan: 'R5'}]->() } } AS tidak_lazim,
          COUNT { (k:Kejadian)-[:TERJADI_DI]->(w) WHERE EXISTS { (k)-[:ANGGOTA_DARI]->() } } AS anggota_kandidat
    """, nama=nama)
    if not data:
        raise HTTPException(404, f"Wilayah {nama} tidak ditemukan.")
    w = data[0]
    w["kejadian_total"] = w["kejadian"]
    where, p = _saring_kejadian(bulan_awal, bulan_akhir, None, jenis, tahun_awal=tahun_awal, tahun_akhir=tahun_akhir)
    if where:
        w.update(baca(f"""
            MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten {{nama: $nama}}), (k)-[:BERJENIS]->(j:JenisBencana)
            {where}
            RETURN count(k) AS kejadian,
              count(CASE WHEN EXISTS {{ (k)-[:DITANDAI {{aturan: 'R3'}}]->() }} THEN 1 END) AS berdampak_besar,
              count(CASE WHEN EXISTS {{ (k)-[:DITANDAI {{aturan: 'R5'}}]->() }} THEN 1 END) AS tidak_lazim,
              count(CASE WHEN EXISTS {{ (k)-[:ANGGOTA_DARI]->() }} THEN 1 END) AS anggota_kandidat""",
            nama=nama, **p)[0])
        wk, pk = _saring_klaster(bulan_awal, bulan_akhir, tahun_awal, tahun_akhir, jenis)
        w["klaster"] = baca(f"""
            MATCH (:Kabupaten {{nama: $nama}})-[:ANGGOTA_KLASTER]->(kl:KlasterWilayah) {wk}
            RETURN count(kl) AS n""", nama=nama, **pk)[0]["n"]
    w["per_jenis"] = baca(f"""
        MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten {{nama: $nama}}),
              (k)-[:BERJENIS]->(j:JenisBencana)
        {where}
        OPTIONAL MATCH (j)-[:TERMASUK]->(g:KelompokBencana)
        RETURN j.nama AS jenis, g.nama AS kelompok, count(k) AS jumlah,
               sum(CASE WHEN EXISTS {{ (k)-[:DITANDAI {{aturan: 'R3'}}]->() }}
                        THEN 1 ELSE 0 END) AS berdampak_besar
        ORDER BY jumlah DESC""", nama=nama, **p)
    return w


def _saring_kejadian(bulan_awal, bulan_akhir, tahun, jenis, wilayah=None, cari=None,
                     tahun_awal=None, tahun_akhir=None):
    syarat, p = [], {}
    if tahun_awal and tahun_akhir and tahun_awal > tahun_akhir:
        tahun_awal, tahun_akhir = tahun_akhir, tahun_awal
    if tahun_awal:
        syarat.append("k.tahun >= $ta")
        p["ta"] = tahun_awal
    if tahun_akhir:
        syarat.append("k.tahun <= $tb")
        p["tb"] = tahun_akhir
    if bulan_awal and bulan_akhir and not (bulan_awal == 1 and bulan_akhir == 12):
        p.update(ba=bulan_awal, bb=bulan_akhir)
        syarat.append("(k.bulan >= $ba AND k.bulan <= $bb)" if bulan_awal <= bulan_akhir
                      else "(k.bulan >= $ba OR k.bulan <= $bb)")
    if tahun:
        syarat.append("k.tahun = $tahun")
        p["tahun"] = tahun
    if jenis:
        daftar = [x for x in ([jenis] if isinstance(jenis, str) else jenis) if x]
        if daftar:
            syarat.append("j.nama IN $jenis")
            p["jenis"] = daftar
    if wilayah:
        syarat.append("w.nama = $wilayah")
        p["wilayah"] = wilayah
    if cari:
        syarat.append("(toLower(w.nama) CONTAINS $rapat OR toLower(j.nama) CONTAINS $cari "
                      "OR toLower(coalesce(k.nama_kejadian, '')) CONTAINS $cari OR k.waktu STARTS WITH $cari)")
        p["cari"] = cari.strip().lower()
        p["rapat"] = re.sub(r"\s+", "", p["cari"])
    return (" WHERE " + " AND ".join(syarat)) if syarat else "", p


@app.get("/api/opsi")
def opsi():
    return baca("""
        MATCH (k:Kejadian) WITH min(k.tahun) AS awal, max(k.tahun) AS akhir
        CALL () { MATCH (j:JenisBencana) OPTIONAL MATCH (j)-[:TERMASUK]->(g)
                  RETURN collect({nama: j.nama, kelompok: g.nama}) AS jenis }
        RETURN awal, akhir, jenis""")[0]


@app.get("/api/ranking")
def ranking(bulan_awal: int = 1, bulan_akhir: int = 12, tahun: int | None = None,
            tahun_awal: int | None = None, tahun_akhir: int | None = None,
            jenis: list[str] | None = Query(None)):
    where, p = _saring_kejadian(bulan_awal, bulan_akhir, tahun, jenis, tahun_awal=tahun_awal, tahun_akhir=tahun_akhir)
    return baca(f"""
        MATCH (w:Kabupaten)
        OPTIONAL CALL (w) {{
          MATCH (k:Kejadian)-[:TERJADI_DI]->(w), (k)-[:BERJENIS]->(j:JenisBencana)
          {where}
          RETURN count(k) AS kejadian,
                 sum(coalesce(k.meninggal, 0) + coalesce(k.hilang, 0)) AS korban_jiwa
        }}
        RETURN w.nama AS nama, w.kode AS kode, coalesce(kejadian, 0) AS kejadian,
               coalesce(korban_jiwa, 0) AS korban_jiwa,
               EXISTS {{ (w)-[:PRIORITAS_UNTUK]->() }} AS prioritas,
               EXISTS {{ (w)-[:RAWAN_TERHADAP]->() }} AS rawan
        ORDER BY kejadian DESC, nama""", **p)


KOLOM_DAMPAK = ["meninggal", "hilang", "luka", "menderita_mengungsi", "rumah_rusak_berat",
                "rumah_rusak_sedang", "rumah_rusak_ringan", "rumah_terendam", "satuan_pendidikan_rusak",
                "rumah_ibadat_rusak", "fasilitas_kesehatan_rusak", "kantor_rusak", "jembatan_rusak"]


@app.get("/api/kejadian")
def daftar_kejadian(halaman: int = 1, per: int = 25, cari: str | None = None, wilayah: str | None = None,
                    jenis: str | None = None, tahun: int | None = None, bulan_awal: int = 1,
                    bulan_akhir: int = 12, urut: str = "terbaru"):
    per = max(5, min(per, 100))
    halaman = max(1, halaman)
    where, p = _saring_kejadian(bulan_awal, bulan_akhir, tahun, jenis, wilayah, cari)
    pola = "MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten), (k)-[:BERJENIS]->(j:JenisBencana)"
    arah = {"terbaru": "k.waktu DESC", "terlama": "k.waktu ASC",
            "korban": "k.meninggal + k.hilang DESC, k.waktu DESC"}.get(urut, "k.waktu DESC")
    dampak = ", ".join(f"{c}: k.{c}" for c in KOLOM_DAMPAK)
    hasil = baca(f"""
        CALL () {{ {pola}{where} RETURN count(k) AS total }}
        CALL () {{
          {pola}{where}
          WITH k, w, j ORDER BY {arah} SKIP $lewati LIMIT $per
          OPTIONAL MATCH (k)-[:PADA_MUSIM]->(m:Musim)
          OPTIONAL MATCH (k)-[:DALAM_KONDISI]->(s:KondisiCuaca)
          OPTIONAL MATCH (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
          OPTIONAL MATCH (j)-[:TERMASUK]->(g:KelompokBencana)
          WITH k, w, j, m, s, c, g ORDER BY {arah}
          RETURN collect({{id: k.id, waktu: k.waktu, tahun: k.tahun, bulan: k.bulan, minggu: k.minggu,
               wilayah: w.nama, kode_wilayah: w.kode, jenis: j.nama, kelompok: g.nama,
               nama_kejadian: k.nama_kejadian, kode_jenis: k.kode_jenis, jumlah: k.jumlah,
               musim: m.nama, kondisi: s.nama,
               dampak: {{{dampak}}},
               cuaca: {{awal_minggu: c.awal_minggu, akhir_minggu: c.akhir_minggu, curah_hujan: c.curah_hujan,
                 jam_hujan: c.jam_hujan, suhu_rata: c.suhu_rata, suhu_maks: c.suhu_maks, suhu_min: c.suhu_min,
                 angin_maks: c.angin_maks, hembusan_maks: c.hembusan_maks, hujan_1w: c.hujan_1w,
                 hujan_2w: c.hujan_2w, hujan_4w: c.hujan_4w}},
               ditandai: [(k)-[d:DITANDAI]->() | d.aturan]}}) AS baris
        }}
        RETURN total, baris""", lewati=(halaman - 1) * per, per=per, **p)[0]
    total, baris = hasil["total"], hasil["baris"]
    return dict(total=total, halaman=halaman, per=per, baris=baris)


@app.get("/api/fakta")
def fakta():
    return baca("""
        CALL () { MATCH (j:JenisBencana) OPTIONAL MATCH (j)-[:TERMASUK]->(g:KelompokBencana)
                  WITH j, g ORDER BY g.nama, j.nama
                  RETURN collect({jenis: j.nama, kelompok: g.nama,
                                  catatan: COUNT { (:Kejadian)-[:BERJENIS]->(j) }}) AS f1 }
        CALL () { MATCH (m:Musim) RETURN collect({musim: m.nama, bulan: m.bulan,
                  catatan: COUNT { (:Kejadian)-[:PADA_MUSIM]->(m) }}) AS f2 }
        CALL () { MATCH (s:KondisiCuaca) RETURN collect({kondisi: s.nama, batas_mm: s.batas_mm,
                  catatan: COUNT { (:Kejadian)-[:DALAM_KONDISI]->(s) }}) AS f3 }
        CALL () { MATCH (a:Kabupaten)-[:BERTETANGGA_DENGAN]->(b:Kabupaten) WHERE a.nama < b.nama
                  WITH a, b ORDER BY a.nama, b.nama
                  RETURN collect({dari: a.nama, ke: b.nama}) AS f5 }
        RETURN f1, f2, f3, f5,
               COUNT { (:Kejadian) } AS kejadian, COUNT { (:Kabupaten) } AS kabupaten,
               COUNT { (:JenisBencana) } AS jenis, COUNT { (:CuacaMingguan) } AS cuaca_mingguan""")[0]


@app.get("/api/wilayah/{nama}/ringkas")
def ringkas_wilayah(nama: str, bulan_awal: int = 1, bulan_akhir: int = 12,
                    tahun_awal: int | None = None, tahun_akhir: int | None = None,
                    jenis: list[str] | None = Query(None)):
    where, p = _saring_kejadian(bulan_awal, bulan_akhir, None, jenis, tahun_awal=tahun_awal, tahun_akhir=tahun_akhir)
    jumlah = ", ".join(f"sum(coalesce(k.{c}, 0)) AS {c}" for c in KOLOM_DAMPAK)
    data = baca(f"""
        MATCH (w:Kabupaten {{nama: $nama}})
        OPTIONAL CALL (w) {{
          MATCH (k:Kejadian)-[:TERJADI_DI]->(w), (k)-[:BERJENIS]->(j:JenisBencana) {where}
          RETURN k
        }}
        RETURN {jumlah}""", nama=nama, **p)
    per_tahun = baca("""
        MATCH (k:Kejadian)-[:TERJADI_DI]->(:Kabupaten {nama: $nama})
        RETURN k.tahun AS tahun, count(k) AS jumlah ORDER BY tahun""", nama=nama)
    per_bulan = baca("""
        MATCH (k:Kejadian)-[:TERJADI_DI]->(:Kabupaten {nama: $nama}), (k)-[:BERJENIS]->(j)
        OPTIONAL MATCH (j)-[:TERMASUK]->(g:KelompokBencana)
        RETURN k.bulan AS bulan, g.nama AS kelompok, count(k) AS jumlah ORDER BY bulan""", nama=nama)
    return dict(dampak=data[0] if data else {}, per_tahun=per_tahun, per_bulan=per_bulan)
