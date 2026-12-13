# Knowledge-Based System for Disaster Event Patterns in East Java

RSBP final project. A Neo4j knowledge graph built from BNPB DIBI disaster records (2008–2026) and
Open-Meteo weekly weather, with facts F1–F5 and inference rules R1–R8, served through a FastAPI
backend and a React web interface. The web interface is in Indonesian, matching the report.

## Project structure

```
.
├── api/                         FastAPI backend (Vercel service "api", public at /api)
│   ├── index.py                 runs cypher/R*.cypher and the read-only queries for the UI
│   ├── requirements.txt         dependencies installed by Vercel
│   └── cypher/
│       ├── load_data.cypher         loads the data and knowledge base into Neo4j (6 steps)
│       ├── R1.cypher ... R8.cypher  one query per inference rule
│       └── view_results.cypher      queries for inspecting rule results
├── data/
│   ├── dibi_bnpb_with_weekly_weather.csv   DIBI BNPB + Open-Meteo weekly weather (5,804 rows, 39 columns)
│   ├── tetangga_dibi.json                  neighbouring regencies/cities (38 regions, 69 pairs)
│   └── tetangga_dibi.csv                   the same neighbours for LOAD CSV in Neo4j (138 rows)
├── scripts/
│   ├── compute_rules.py         facts F1–F5, rules R1–R8, and test cases with pandas
│   ├── build_neighbors.py       builds tetangga_dibi.json from a TopoJSON map
│   ├── load_aura.py             loads the data into Neo4j AuraDB
│   ├── run_rules.py             runs R1–R8 on Neo4j from the command line
│   ├── neo4j_connection.py      shared Neo4j connection and Cypher file reader
│   └── requirements.txt         dependencies for the scripts
├── web/                         React 19 + Vite frontend (Vercel service "web", public at /)
│   └── src/
│       ├── App.jsx, api.js, components.jsx, seasons.jsx, style.css
│       ├── ChoroplethMap.jsx, Welcome.jsx
│       ├── data/east-java.json  regency boundaries (geoBoundaries, CC BY 3.0 IGO)
│       └── pages/               Home, History, Knowledge, Results, Rules, RegionGraph
├── report/                      Typst report (main.typ, main.pdf, assets, fonts, refs)
├── archive/                     material no longer used by the app (see below)
├── vercel.json, .vercelignore   Vercel deployment config
└── .env.example                 environment variables template
```

Data file names (`tetangga_dibi.*`, `dibi_bnpb_with_weekly_weather.csv`) are kept as they are,
because the `LOAD CSV` queries in the report appendix refer to them by name.

## Running locally

Requires Python 3.10+, Node.js 20+, and a Neo4j 5.x database with APOC (used by R2). Tested on
Neo4j AuraDB Free 5.27.

```bash
cp .env.example .env                    # fill in the Neo4j credentials
python -m venv .venv && source .venv/bin/activate
pip install -r api/requirements.txt uvicorn
uvicorn api.index:app --reload --port 8000          # terminal 1
cd web && npm install && npm run dev                 # terminal 2, open http://localhost:5173
```

Vite forwards `/api` requests to `http://127.0.0.1:8000` during development.

### Loading the knowledge graph

```bash
pip install -r scripts/requirements.txt
python scripts/load_aura.py              # data + knowledge base
python scripts/run_rules.py              # all rules; or e.g. R3 R6 R7; --hapus deletes all results
```

`load_aura.py` runs `api/cypher/load_data.cypher` with `LOAD CSV` replaced by batches of CSV rows,
because AuraDB cannot read `file:///`. On a local Neo4j the Cypher file can also be run directly
after copying the CSV files into the `import` folder. R7 uses the results of R3 and R6, and R8 uses
R4 and R7. All queries use `MERGE`, so they are safe to re-run.

Expected graph size: 10,369 nodes and 29,207 relationships before inference, plus 392 nodes and
2,672 relationships produced by the rules.

### Checking the numbers with pandas

```bash
python scripts/compute_rules.py          # writes to results/ (ignored by git)
```

| Rule | Result |
|---|---|
| R1 | 23 candidates from 94 records |
| R2 | 339 clusters (third-quartile threshold = 3 regions) |
| R3 | 570 high-impact events (9.8%; third quartile of heavily damaged houses = 5) |
| R4 | 123 recurring patterns (third quartile = 8 years) |
| R5 | 305 unusual events (296 wet in dry season + 9 dry in wet season) |
| R6 | 21 vulnerable regions (11 wet, 10 dry; third quartiles 158 and 32.75) |
| R7 | 6 high-priority regions (third quartile 25) |
| R8 | 28 recommendations, 19 with cross-region coordination |

The script ends with `Semua kasus uji sesuai: True` when every test case in section 2.5 of the
report passes.

### Rebuilding the neighbour facts (optional)

```bash
git clone --depth 1 https://github.com/ghapsara/indonesia-atlas
python scripts/build_neighbors.py "indonesia-atlas/kabupaten-kota/Jawa Timur/jawa-timur-simplified-topo.json" data/tetangga_dibi.json
```

### Compiling the report

```bash
cd report && typst compile main.typ main.pdf
```

The report uses Liberation Serif and DejaVu Sans Mono; without them Typst falls back to other
fonts and the page layout may shift slightly.

## Deploying to Vercel

1. Import the repository into Vercel with the project folder as the Root Directory. `vercel.json`
   defines two services: `api` (FastAPI, `api/`) and `web` (Vite, `web/`, built to `web/dist`).
   The Cypher files live in `api/cypher/` because a service only bundles its own root folder.
2. In Project Settings > Environment Variables, add `NEO4J_URI`, `NEO4J_USERNAME`,
   `NEO4J_PASSWORD`, `NEO4J_DATABASE`, and `KUNCI_AKSES`.
3. Deploy. `/api/*` is routed to the `api` service, which receives the original `/api/...` path;
   everything else goes to the `web` service. The browser calls `/api` directly, so the services
   need no bindings. Run `vercel dev` to test both services together locally.

Set `KUNCI_AKSES` on any public deployment: without it, anyone with the link can run rules and
delete results. With it, write actions require the key (entered in the "Kunci akses" field in the
UI), while reading results stays open.

`.vercelignore` keeps `archive/`, `report/`, `scripts/`, and `data/` out of the upload; only
`api/` and `web/` are deployed.

## Archive

`archive/` holds material that the app no longer uses, kept for reference:

- `demo/`: standalone animated demo (Vite + React) and `demo-bencana.mp4` for presentation slides.
- `hasil/`: earlier output of the pandas script (JSON/CSV).
- `ref/`: the original UI mockup.
- `uv-package/`: the empty uv package scaffold (`src/`, `pyproject.toml`, `.python-version`).
- `requirements.txt`: the former root requirements (pandas, typst, neo4j).

## Notes

- The queries in `api/cypher/` match Chapter III and Appendices A.4–A.5 of the report, and their
  results in Neo4j match the pandas script.
- Relative thresholds (R2, R3, R4, R6, R7) use the third quartile of the data, so they change when
  the data changes.
- Weather data only exists for weeks that have a disaster record, so the "all weeks" baseline is
  not every calendar week.
