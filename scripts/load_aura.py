import csv
import sys
import time

from neo4j_connection import PROYEK, POLA_LOAD_CSV, buka, pernyataan

UKURAN_BATCH = 1000


def baca_csv(nama):
    with open(PROYEK / "data" / nama, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def main():
    driver, db = buka()
    cache = {}
    with driver.session(database=db) as s:
        for i, q in enumerate(pernyataan("load_data.cypher"), 1):
            ringkas = " ".join(q.split())[:70]
            mulai = time.time()
            m = POLA_LOAD_CSV.search(q)
            if m:
                berkas, var = m.groups()
                baris = cache.setdefault(berkas, baca_csv(berkas))
                q2 = POLA_LOAD_CSV.sub(f"UNWIND $baris AS {var}", q)
                for a in range(0, len(baris), UKURAN_BATCH):
                    s.run(q2, baris=baris[a:a + UKURAN_BATCH]).consume()
            else:
                s.run(q).consume()
            print(f"[{i:2}] {time.time() - mulai:5.1f} dtk  {ringkas}")

        print("\nUkuran graf:")
        for r in s.run("MATCH (n) RETURN labels(n)[0] AS node, count(*) AS jumlah ORDER BY node"):
            print(f"  {r['node']:<18}{r['jumlah']:>7}")
        for r in s.run("MATCH ()-[r]->() RETURN type(r) AS relasi, count(*) AS jumlah ORDER BY relasi"):
            print(f"  {r['relasi']:<22}{r['jumlah']:>7}")
    driver.close()


if __name__ == "__main__":
    sys.exit(main())
