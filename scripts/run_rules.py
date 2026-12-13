import sys

from neo4j_connection import buka, pernyataan

ATURAN = ["R1", "R2", "R3", "R4", "R5", "R6", "R7", "R8"]

HAPUS = [
    "MATCH (n) WHERE n:KandidatPeristiwa OR n:KlasterWilayah OR n:Rekomendasi DETACH DELETE n",
    "MATCH (p:PenandaKejadian) DETACH DELETE p",
    "MATCH ()-[r:BERULANG_PADA|RAWAN_TERHADAP|PRIORITAS_UNTUK]->() DELETE r",
]

HITUNG = """
MATCH ()-[r]->() WHERE r.aturan IS NOT NULL
RETURN r.aturan AS aturan, type(r) AS relasi, count(*) AS jumlah
ORDER BY aturan, relasi
"""


def main(argv):
    driver, db = buka()
    with driver.session(database=db) as s:
        if "--hapus" in argv:
            for q in HAPUS:
                s.run(q).consume()
            print("Hasil inferensi dihapus.")
            return
        pilih = [a.upper() for a in argv] or ATURAN
        for kode in pilih:
            for q in pernyataan(f"{kode}.cypher"):
                c = s.run(q).consume().counters
                print(f"{kode}: +{c.nodes_created} node, +{c.relationships_created} relasi, "
                      f"{c.properties_set} properti diisi")
        print("\nJumlah relasi hasil inferensi di graf:")
        for r in s.run(HITUNG):
            print(f"  {r['aturan']:<4}{r['relasi']:<20}{r['jumlah']:>6}")
    driver.close()


if __name__ == "__main__":
    main(sys.argv[1:])
