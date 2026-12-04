# Phase 2: Store

## Goal
Load the two raw JSON files from Phase 1 into a DuckDB database file (`data/warehouse.duckdb`) as tables in a `raw` schema. No cleaning yet: the tables hold exactly what is in the files, so Phase 3 can do all the cleaning in SQL.

## What goes where

| Raw file (from Phase 1) | DuckDB table | Rows expected |
|---|---|---|
| `data/raw/hospital_general_info.json` | `raw.hospital_general_info` | **121** |
| `data/raw/inpatient_provider_drg_2024.json` | `raw.inpatient_provider_drg_2024` | **4,459** |

## Key decisions
- **Every column loads as text (VARCHAR).** CMS sent every value as a string (`"Tot_Dschrgs": "13"`, `"hospital_overall_rating": "4"`). Keeping them as text means the raw layer is a faithful copy; casting to numbers and handling values like `"Not Available"` happens in Phase 3, in SQL, where you can read it. It also keeps leading zeros in codes like `DRG_Cd = "023"` and ZIP codes.
- **DuckDB reads the JSON itself** with its built-in `read_json` function, so there's no row-by-row Python loop and no pandas. The load is one SQL statement per table:
  `CREATE OR REPLACE TABLE raw.<table> AS SELECT * FROM read_json('<file>', ...)`
  **Confirmed in the [DuckDB 2.0 JSON docs](https://duckdb.org/docs/2.0/data/json/loading_json.html):** `read_json` has no "read everything as text" option (unlike `read_csv`'s `all_varchar`), and by default it guesses types (for example, ISO date-time strings become `TIMESTAMPTZ`). So `load.py` passes `columns = {'field': 'VARCHAR', ...}`, built from the field names in the file, plus `format = 'array'` because each file is one JSON list of records.
- **`CREATE OR REPLACE` makes the load safe to rerun.** Running it twice gives the same tables, not doubled rows.
- **Column names stay as CMS named them** (`Rndrng_Prvdr_CCN`, `facility_id`). Renaming to readable names is Phase 3's staging layer.
- **The script checks itself.** After loading, it counts rows in each table and compares them with the number of records in the JSON file. If they differ, it stops with an error.

## Steps
1. Create branch `phase-2-store` and commit this plan.
2. Add `duckdb` to `requirements.txt` (pinned version) and install it in `.venv`.
3. Write `pipeline/load.py` (~40 lines):
   - Connect to `data/warehouse.duckdb` (DuckDB creates the file if it doesn't exist).
   - `CREATE SCHEMA IF NOT EXISTS raw`.
   - For each file: load it into its table, then compare `SELECT COUNT(*)` with the JSON record count and print both.
   - Close the connection.
4. You run `python pipeline\load.py` and check the printed counts.
5. **Your manual step:** open the database and run your first query yourself (see below).
6. Add Phase 2 to `docs/INTERVIEW_GUIDE.md` and the new glossary terms.
7. Commit in small steps, push, open the PR. You merge.

**Commands you'll run (PowerShell, from the repo folder):**
```powershell
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python pipeline\load.py
```

**Your first query.** Recommended: the DuckDB command-line tool, so you're typing SQL directly at the database, the same way you'd use SSMS or a SQL prompt.
```powershell
winget install DuckDB.cli
```
Then open a new terminal in the repo folder and run:
```powershell
duckdb data\warehouse.duckdb
```
```sql
SELECT COUNT(*) FROM raw.hospital_general_info;          -- expect 121
SELECT COUNT(*) FROM raw.inpatient_provider_drg_2024;    -- expect 4459
DESCRIBE raw.inpatient_provider_drg_2024;                 -- every column VARCHAR
.quit
```
Heads-up: only one program can write to a DuckDB file at a time. Type `.quit` before rerunning `load.py`, or the script will report that the file is locked.

## Files to touch
- `docs/plans/phase-2-store.md` (this file)
- `requirements.txt` (add `duckdb`)
- `pipeline/load.py` (new)
- `docs/INTERVIEW_GUIDE.md` (Phase 2 notes + glossary)
- `data/warehouse.duckdb` (created by the script; already gitignored by `data/` and `*.duckdb`)

## How we'll know it worked
- `load.py` prints 121 / 121 and 4,459 / 4,459 (table rows / JSON records) and finishes without errors.
- Your `SELECT COUNT(*)` queries return the same numbers (this is the "Done when" from the project plan: counts match Phase 1).
- `DESCRIBE` shows every column as `VARCHAR`.
- Running `load.py` a second time gives the same counts (not doubled).
- `git status` shows nothing under `data/`.

## Out of scope (later phases)
- Casting types, renaming columns, the `staging` and `marts` schemas, data quality checks, Parquet export (all Phase 3).
- `run_pipeline.py`, the single command that runs ingest + load + transform (Phase 3).
- Load timestamps or history of past loads. One snapshot, replaced on each run, is enough here.

## What I'll learn
- What a database schema is and why we separate `raw` from the cleaned layers.
- How Python talks to a database: connect, run SQL, close.
- Why the raw layer keeps everything as text, and why loads should be safe to rerun.
- Querying a database file directly from the command line.

## New terms (to add to the glossary)
| Term | Analogy |
|---|---|
| **Schema** | A folder inside the database. `raw` holds the untouched deliveries; `staging` and `marts` (Phase 3) hold the prepped versions. |
| **VARCHAR** | A text column. Like formatting an Excel column as Text so `023` doesn't turn into `23`. |
| **Idempotent (safe to rerun)** | Restocking a supply cart to its par level: do it twice and you still have the right count, not double. |
| **`read_json`** | DuckDB's built-in reader: you point it at a file and query it like a table. |
| **Database connection** | Picking up the phone to the database: open the line, send SQL, hang up. |
| **File lock** | A patient chart checked out to one clinician: others can't write in it until it's returned. |

## Open question
- ~~DuckDB CLI or Python for the first query?~~ Decided: DuckDB CLI (installed with `winget`).

## Status (2026-12-04)
- **Done:** `pipeline/load.py` loads 121 hospitals and 4,459 inpatient rows into `raw` tables in `data/warehouse.duckdb`, all columns VARCHAR; a rerun gives the same counts. David ran the load and his first queries in the DuckDB CLI, and the counts match Phase 1. Interview guide updated with Phase 2.
- **In progress:** PR for branch `phase-2-store`, waiting for David to merge.
- **Next step:** Phase 3 (Transform): staging SQL (rename columns, cast types, handle "Not Available"), marts (`dim_hospital`, `fact_inpatient_drg`), checks, Parquet export, `run_pipeline.py`. David builds `seeds/unc_health_hospitals.csv`. New session, starting with the Phase 3 plan.
- **Open questions:** Phase 3 still needs to handle CCN 340073 (Duke Health Raleigh Hospital, inpatient rows but no hospital-list entry) with a LEFT JOIN.
