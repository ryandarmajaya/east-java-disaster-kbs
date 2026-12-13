import argparse
import json
import os
from collections import defaultdict

import pandas as pd

p = argparse.ArgumentParser()
p.add_argument("--csv", default="data/dibi_bnpb_with_weekly_weather.csv")
p.add_argument("--tetangga", default="data/tetangga_dibi.json")
p.add_argument("--keluar", default="results")
arg = p.parse_args()
os.makedirs(arg.keluar, exist_ok=True)

df = pd.read_csv(arg.csv)
adj = {k: set(v) for k, v in json.load(open(arg.tetangga, encoding="utf-8")).items()}

GOLONGAN = {
    "Banjir": "Basah", "Longsor": "Basah", "Cuaca ekstrem": "Basah",
    "Gelombang pasang / Abrasi": "Basah",
    "Kekeringan": "Kering", "Kebakaran hutan dan lahan": "Kering",
    "Gempabumi": "Geologi", "Erupsi gunung api": "Geologi", "Tsunami": "Geologi",
    "Gagal teknologi": "Nonalam", "Kebakaran permukiman": "Nonalam",
}
df["kel"] = df["Jenis Bencana"].map(GOLONGAN)


def musim(bulan):
    if bulan in (12, 1, 2, 3):
        return "hujan"
    if bulan in (6, 7, 8, 9):
        return "kemarau"
    return "peralihan"


df["musim"] = df["Bulan"].map(musim)

df["basah"] = df["rainfall_prev_4w"] >= 150

DAMPAK = {
    "Korban jiwa": ["Meninggal", "Hilang"],
    "Korban terdampak": ["Luka / Sakit", "menderita_mengungsi"],
    "Kerusakan rumah": ["Rumah Rusak Berat", "Rumah Rusak Sedang", "Rumah Rusak Ringan", "Rumah Terendam"],
    "Kerusakan fasilitas umum": ["Satuan Pendidikan Rusak", "Rumah Ibadat Rusak",
                                 "Fasilitas Pelayanan Kesehatan Rusak", "Kantor Rusak", "Jembatan Rusak"],
}

hidro = df[df["kel"].isin(["Basah", "Kering"])].copy()
hasil = {}


def q3(seri):
    return float(pd.Series(seri).quantile(0.75))


pecah = df[(df["Jumlah Kejadian"] > 0) & (df["Jumlah Kejadian"] < 1)]
g1 = pecah.groupby(["Tanggal / Waktu Kejadian", "Kode Jenis Kejadian"]).agg(
    catatan=("id", "size"), wilayah=("Kabupaten", "nunique"),
    bobot=("Jumlah Kejadian", "sum"))
g1 = g1[g1["wilayah"] >= 2]
hasil["R1"] = {"kandidat": len(g1), "catatan": int(g1["catatan"].sum())}


def komponen(simpul):
    simpul, terlihat, hasil_k = set(simpul), set(), []
    for n in simpul:
        if n in terlihat:
            continue
        tumpukan, c = [n], set()
        while tumpukan:
            x = tumpukan.pop()
            if x in c:
                continue
            c.add(x)
            tumpukan += [y for y in adj[x] if y in simpul and y not in c]
        terlihat |= c
        hasil_k.append(c)
    return hasil_k


kelompok_terhubung = []
for (jenis, minggu), g in df.groupby(["Jenis Bencana", "week_start_weather"]):
    for c in komponen(g["Kabupaten"].unique()):
        if len(c) >= 2:
            kelompok_terhubung.append((jenis, minggu, c))
ukuran = pd.Series([len(c) for _, _, c in kelompok_terhubung])
ambang_r2 = q3(ukuran)
klaster = [x for x in kelompok_terhubung if len(x[2]) >= ambang_r2]
hasil["R2"] = {"kelompok_terhubung": len(ukuran), "kuartil_ketiga_ukuran": ambang_r2,
               "klaster": len(klaster)}

rrb = df.loc[df["Rumah Rusak Berat"] > 0, "Rumah Rusak Berat"]
ambang_r3 = q3(rrb)
df["besar"] = (df["Meninggal"] > 0) | (df["Hilang"] > 0) | (df["Rumah Rusak Berat"] >= ambang_r3)
hasil["R3"] = {"kuartil_ketiga_rumah_rusak_berat": ambang_r3,
               "berdampak_besar": int(df["besar"].sum()),
               "persen": round(df["besar"].mean() * 100, 1)}
hidro = df[df["kel"].isin(["Basah", "Kering"])].copy()

tahun = (hidro.groupby(["Kabupaten", "Jenis Bencana", "musim"])["Tahun"]
         .nunique().reset_index(name="tahun"))
ambang_r4 = q3(tahun["tahun"])
pola = tahun[tahun["tahun"] >= ambang_r4].copy()
pola["kel"] = pola["Jenis Bencana"].map(GOLONGAN)
hasil["R4"] = {"kombinasi": len(tahun), "kuartil_ketiga_tahun": ambang_r4, "pola": len(pola)}

a = hidro[(hidro["kel"] == "Basah") & (hidro["musim"] == "kemarau") & (~hidro["basah"])]
b = hidro[(hidro["kel"] == "Kering") & (hidro["musim"] == "hujan") & (hidro["basah"])]
hasil["R5"] = {"basah_di_kemarau_kering": len(a), "kering_di_hujan_basah": len(b),
               "total": len(a) + len(b)}

semua = sorted(df["Kabupaten"].unique())
jumlah = (hidro.groupby(["Kabupaten", "kel"]).size().unstack(fill_value=0)
          .reindex(semua, fill_value=0))
ambang_r6 = {g: q3(jumlah[g]) for g in ("Basah", "Kering")}
rawan = [(k, g) for g in ("Basah", "Kering") for k in semua if jumlah.loc[k, g] >= ambang_r6[g]]
hasil["R6"] = {"kuartil_ketiga": ambang_r6, "rawan": len(rawan),
               "basah": sum(1 for _, g in rawan if g == "Basah"),
               "kering": sum(1 for _, g in rawan if g == "Kering")}

besar_per = hidro[hidro["besar"]].groupby(["Kabupaten", "kel"]).size()
besar_rawan = pd.Series({x: int(besar_per.get(x, 0)) for x in rawan})
ambang_r7 = q3(besar_rawan)
prioritas = [x for x in rawan if besar_rawan[x] >= ambang_r7]
hasil["R7"] = {"kuartil_ketiga": ambang_r7, "prioritas": len(prioritas),
               "wilayah": {f"{k} ({g})": int(besar_rawan[(k, g)]) for k, g in prioritas}}

daftar_prior = set(prioritas)
rek = pola[[(k, g) in daftar_prior for k, g in zip(pola["Kabupaten"], pola["kel"])]]
wilayah_prior = {k for k, _ in prioritas}
koordinasi = {k: sorted(adj[k] & wilayah_prior) for k in wilayah_prior if adj[k] & wilayah_prior}
hasil["R8"] = {"rekomendasi": len(rek),
               "dengan_koordinasi": int(rek["Kabupaten"].isin(koordinasi).sum()),
               "pasangan_koordinasi": koordinasi}

uji = {}
pasang = sum(len(v) for v in adj.values()) // 2
simetris = all(k in adj[y] for k, v in adj.items() for y in v)
uji["F1"] = (df["kel"].isna().sum() == 1 and (df["Jenis Bencana"].nunique() == 12))
uji["F2"] = (musim(2) == "hujan" and musim(7) == "kemarau" and musim(11) == "peralihan")
uji["F3"] = bool((df.loc[df["id"].str.startswith("2d110b70"), "rainfall_prev_4w"].iloc[0] < 150))
kolom = [c for v in DAMPAK.values() for c in v]
uji["F4"] = len(kolom) == 13 and len(set(kolom)) == 13 and all(c in df.columns for c in kolom)
uji["F5"] = (set(adj) == set(df["Kabupaten"].unique()) and simetris and pasang == 69)
x = df[df["week_start_weather"].astype(str).str.startswith("2009-01-26")
       & (df["Jenis Bencana"] == "Banjir")]
uji["R2_26jan2009"] = sorted(len(c) for c in komponen(x["Kabupaten"].unique())) == [3, 3, 9]
uji["R3_14e2abb9"] = bool(df.loc[df["id"].str.startswith("14e2abb9"), "besar"].iloc[0])
bj = tahun[(tahun["Kabupaten"] == "Bojonegoro") & (tahun["Jenis Bencana"] == "Banjir")
           & (tahun["musim"] == "hujan")]["tahun"].iloc[0]
uji["R4_bojonegoro_banjir_hujan_19_tahun"] = bool(bj == 19)
t = hidro[hidro["id"].str.startswith("2d110b70")].iloc[0]
uji["R5_2d110b70"] = bool(t["kel"] == "Basah" and t["musim"] == "kemarau" and not t["basah"])
uji["R6_bojonegoro_355_vs_158"] = (int(jumlah.loc["Bojonegoro", "Basah"]) == 355
                                   and ambang_r6["Basah"] == 158)
uji["R7_bojonegoro_54_vs_25"] = (int(besar_rawan[("Bojonegoro", "Basah")]) == 54
                                 and ambang_r7 == 25)
uji["R8_bojonegoro_tuban"] = bool(("Bojonegoro", "Banjir", "hujan") in
                                  set(map(tuple, rek[["Kabupaten", "Jenis Bencana", "musim"]].values))
                                  and "Tuban" in koordinasi.get("Bojonegoro", []))
hasil["kasus_uji"] = {k: bool(v) for k, v in uji.items()}

print(json.dumps(hasil, indent=1, ensure_ascii=False, default=str))
json.dump(hasil, open(os.path.join(arg.keluar, "hasil_aturan.json"), "w", encoding="utf-8"),
          indent=1, ensure_ascii=False, default=str)
pola.to_csv(os.path.join(arg.keluar, "R4_pola_berulang.csv"), index=False)
rek.to_csv(os.path.join(arg.keluar, "R8_rekomendasi.csv"), index=False)
print("\nSemua kasus uji sesuai:", all(uji.values()))
