MATCH ()-[r]->()
WHERE r.aturan IS NOT NULL
RETURN r.aturan AS aturan, type(r) AS relasi, count(*) AS jumlah
ORDER BY aturan, relasi;

MATCH (n)
WHERE n:KandidatPeristiwa OR n:KlasterWilayah OR n:PenandaKejadian OR n:Rekomendasi
RETURN labels(n)[0] AS jenis_node, count(*) AS jumlah;

MATCH (k:Kejadian)-[:ANGGOTA_DARI]->(p:KandidatPeristiwa),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)
WITH p, j, count(k) AS catatan, collect(DISTINCT w.nama) AS wilayah
RETURN p.waktu AS waktu, j.nama AS jenis, catatan,
       round(p.total_bobot, 2) AS total_bobot, wilayah
ORDER BY catatan DESC, waktu;

MATCH (kl:KlasterWilayah)<-[:ANGGOTA_KLASTER]-(w:Kabupaten)
WITH kl, collect(w.nama) AS wilayah
RETURN kl.jenis AS jenis, kl.minggu AS minggu_mulai, kl.ukuran AS ukuran,
       wilayah
ORDER BY ukuran DESC, minggu_mulai
LIMIT 20;

MATCH (k:Kejadian)-[:DITANDAI {aturan: 'R3'}]->(:PenandaKejadian),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)
RETURN k.waktu AS waktu, w.nama AS wilayah, j.nama AS jenis,
       k.meninggal AS meninggal, k.hilang AS hilang,
       k.rumah_rusak_berat AS rumah_rusak_berat
ORDER BY k.meninggal + k.hilang DESC, k.rumah_rusak_berat DESC
LIMIT 20;

MATCH (w:Kabupaten)-[b:BERULANG_PADA]->(j:JenisBencana)
RETURN w.nama AS wilayah, j.nama AS jenis, b.musim AS musim,
       b.jumlah_tahun AS jumlah_tahun
ORDER BY jumlah_tahun DESC, wilayah
LIMIT 30;

MATCH (k:Kejadian)-[:DITANDAI {aturan: 'R5'}]->(:PenandaKejadian),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana),
      (k)-[:PADA_MUSIM]->(m:Musim),
      (k)-[:DALAM_KONDISI]->(s:KondisiCuaca),
      (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
RETURN k.waktu AS waktu, w.nama AS wilayah, j.nama AS jenis,
       m.nama AS musim, s.nama AS kondisi, c.hujan_4w AS hujan_4_minggu_mm
ORDER BY waktu DESC
LIMIT 30;

MATCH (w:Kabupaten)-[r:RAWAN_TERHADAP]->(g:KelompokBencana)
RETURN g.nama AS kelompok, w.nama AS wilayah, r.banyak AS banyak_catatan
ORDER BY kelompok, banyak_catatan DESC;

MATCH (w:Kabupaten)-[r:PRIORITAS_UNTUK]->(g:KelompokBencana)
RETURN w.nama AS wilayah, g.nama AS kelompok, r.besar AS catatan_berdampak_besar
ORDER BY catatan_berdampak_besar DESC;

MATCH (w:Kabupaten)-[:DIREKOMENDASIKAN]->(r:Rekomendasi)
RETURN w.nama AS wilayah, r.jenis AS jenis_bencana, r.musim AS musim,
       r.jumlah_tahun AS jumlah_tahun, r.koordinasi AS koordinasi_dengan
ORDER BY wilayah, jumlah_tahun DESC;

MATCH (w:Kabupaten {nama: 'Bojonegoro'})
RETURN
  [(w)-[x:RAWAN_TERHADAP]->(g) | {kelompok: g.nama, catatan: x.banyak}] AS rawan,
  [(w)-[y:PRIORITAS_UNTUK]->(g) | {kelompok: g.nama, besar: y.besar}] AS prioritas,
  [(w)-[z:BERULANG_PADA]->(j) |
     {jenis: j.nama, musim: z.musim, tahun: z.jumlah_tahun}] AS pola,
  [(w)-[:DIREKOMENDASIKAN]->(r) |
     {jenis: r.jenis, musim: r.musim, koordinasi: r.koordinasi}] AS rekomendasi;

MATCH p = (w:Kabupaten)-[:PRIORITAS_UNTUK]->(:KelompokBencana)
RETURN p;

MATCH p = (w:Kabupaten)-[:DIREKOMENDASIKAN]->(:Rekomendasi)
OPTIONAL MATCH q = (w)-[:BERTETANGGA_DENGAN]->(t:Kabupaten)
                   -[:PRIORITAS_UNTUK]->(g:KelompokBencana)
WHERE (w)-[:PRIORITAS_UNTUK]->(g)
RETURN p, q;

MATCH (kl:KlasterWilayah)
WHERE kl.ukuran >= 10
WITH kl
ORDER BY kl.ukuran DESC, kl.minggu
LIMIT 3
MATCH p = (:Kabupaten)-[:ANGGOTA_KLASTER]->(kl)
RETURN p;
