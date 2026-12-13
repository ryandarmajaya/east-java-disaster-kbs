import os
import re
from pathlib import Path

from neo4j import GraphDatabase

PROYEK = Path(__file__).resolve().parent.parent
CYPHER = PROYEK / "api" / "cypher"


def muat_env():
    berkas = PROYEK / ".env"
    if not berkas.exists():
        return
    for baris in berkas.read_text(encoding="utf-8").splitlines():
        baris = baris.strip()
        if baris and not baris.startswith("#") and "=" in baris:
            k, v = baris.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip())


def buka():
    muat_env()
    driver = GraphDatabase.driver(
        os.environ["NEO4J_URI"],
        auth=(os.environ["NEO4J_USERNAME"], os.environ["NEO4J_PASSWORD"]),
    )
    driver.verify_connectivity()
    return driver, os.environ.get("NEO4J_DATABASE") or None


def pernyataan(nama_berkas):
    teks = (CYPHER / nama_berkas).read_text(encoding="utf-8")
    bersih = "\n".join(b for b in teks.splitlines() if not b.lstrip().startswith("//"))
    return [p.strip() for p in bersih.split(";") if p.strip()]


POLA_LOAD_CSV = re.compile(
    r"LOAD CSV WITH HEADERS FROM\s+'file:///([^']+)'\s+AS\s+(\w+)", re.IGNORECASE
)
