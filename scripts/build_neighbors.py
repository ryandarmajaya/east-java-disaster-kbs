import json
import sys
from collections import defaultdict

if len(sys.argv) < 2:
    sys.exit("Pemakaian: python scripts/build_neighbors.py <berkas-topojson> [keluaran.json]")
berkas = sys.argv[1]
keluar = sys.argv[2] if len(sys.argv) > 2 else "data/tetangga_dibi.json"

topo = json.load(open(berkas, encoding="utf-8"))
geom = next(iter(topo["objects"].values()))["geometries"]


def nama_dibi(g):
    nama = g["properties"]["kabkot"]
    kode = int(g["id"].split("-")[1])
    if kode >= 70 and nama not in ("Surabaya", "Batu"):
        return "Kota" + nama
    return nama


def semua_arc(arcs):
    for a in arcs:
        if isinstance(a, list):
            yield from semua_arc(a)
        else:
            yield a if a >= 0 else ~a


pemilik = defaultdict(set)
for g in geom:
    for a in semua_arc(g["arcs"]):
        pemilik[a].add(nama_dibi(g))

tetangga = defaultdict(set)
for anggota in pemilik.values():
    for x in anggota:
        tetangga[x] |= anggota - {x}

hasil = {k: sorted(v) for k, v in sorted(tetangga.items())}
for g in geom:
    hasil.setdefault(nama_dibi(g), [])
json.dump(hasil, open(keluar, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
pasang = sum(len(v) for v in hasil.values()) // 2
print(f"{len(hasil)} kabupaten/kota, {pasang} pasang bertetangga -> {keluar}")
