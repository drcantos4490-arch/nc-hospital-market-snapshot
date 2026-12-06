# Phase 3: Transform

## Goal
Turn the two all-text `raw` tables into clean, typed, report-ready tables using SQL files that DuckDB runs: a `staging` layer (rename + cast) and a `marts` layer (a small star schema for Power BI). Then run data quality checks, export the marts to Parquet in `data/marts/`, and add `run_pipeline.py` so one command rebuilds everything.

## What I found in the raw data (checked 2026-12-04)
- **Every numeric field casts cleanly.** All 4,459 inpatient rows convert `Tot_Dschrgs` and the payment columns to numbers with no failures.
- **Star ratings:** 1–5 for 90 hospitals; `"Not Available"` for 31 (mostly psychiatric, VA, and critical access hospitals). These become NULL, not 0, so they don't drag averages down.
- **Smallest discharge count is 11.** CMS hides any hospital × DRG with fewer than 11 discharges to protect patient privacy. So the totals undercount slightly; worth a footnote in the report.
- **Grain checks out:** 4,459 rows = 4,459 distinct (CCN, DRG) pairs. 78 hospitals, 354 DRGs, each DRG code has one description.
- **One orphan hospital:** CCN 340073 (Duke Health Raleigh Hospital) has inpatient rows but isn't in the hospital list (known from Phase 1).
- **Names differ by source.** The hospital list uses legal names in capitals ("CAROLINAS MEDICAL CENTER-NORTHEAST"); the inpatient file uses current brand names ("Atrium Health Cabarrus"). We join on CCN and show the brand name.

## The tables we'll build

```
raw.*  ──►  staging.* (views)  ──►  marts.* (tables)  ──►  data/marts/*.parquet
```

| Layer | Table | Grain (one row per…) | Rows | What it does |
|---|---|---|---|---|
| raw | `raw.unc_health_hospitals` | UNC Health hospital | ~15 | Your seed CSV, loaded as text like the other raw tables |
| raw | `raw.county_region` | county | ~15 | Your region seed CSV |
| staging | `stg_hospital` | hospital | 121 | Readable names, star rating as INTEGER (NULL for "Not Available") |
| staging | `stg_inpatient_drg` | hospital × DRG | 4,459 | Readable names, discharges INTEGER, dollars DECIMAL |
| staging | `stg_unc_health_hospitals` | UNC Health hospital | ~15 | Trimmed CCNs from the seed |
| staging | `stg_county_region` | county | ~15 | Uppercased, trimmed county names |
| marts | `dim_hospital` | hospital | **122** | 121 from the list + 340073 from the inpatient file; `is_unc_health` flag |
| marts | `dim_drg` | DRG | 354 | DRG code + description, for the DRG slicer |
| marts | `fact_inpatient_drg` | hospital × DRG | 4,459 | Discharges and payments; keys to both dimensions |

**`dim_hospital` columns:** `ccn`, `hospital_name` (brand name from the inpatient file, falls back to the list name), `city`, `county`, `zip_code`, `hospital_type`, `ownership`, `emergency_services`, `region`, `star_rating`, `is_unc_health`, `unc_relationship` (Owned / Managed), `unc_joined_year`, `has_inpatient_data`.

**`fact_inpatient_drg` columns:** `ccn`, `drg_code`, `total_discharges`, `avg_submitted_charge`, `avg_total_payment`, `avg_medicare_payment`, and `total_medicare_payment` (= discharges × average).

## Key decisions
- **Staging = views, marts = tables.** Staging is a saved query (always reflects `raw`, takes no space); marts are real tables because they're what we export and check.
- **"Not Available" → NULL with an explicit `CASE`, not `TRY_CAST`.** `TRY_CAST` turns *any* bad value into NULL silently. The `CASE` handles the one value we expect and lets the cast fail loudly if CMS ever sends something new.
- **Money as `DECIMAL(12,2)`, not floating point.** Exact cents; no `0.30000000004` surprises.
- **Add `dim_drg`.** CLAUDE.md names `dim_hospital` and `fact_inpatient_drg`; a third, tiny dimension makes a proper star schema (the glossary's "labels on the receipts") and gives Power BI a clean DRG slicer. The fact keeps only `drg_code`.
- **Keep the orphan hospital by putting it in `dim_hospital`**, instead of a LEFT JOIN that leaves a fact row pointing at nothing. Power BI would show that as a "(Blank)" hospital. Its row comes from the inpatient file, with NULL star rating and `has_inpatient_data = true`.
- **Store `total_medicare_payment` in the fact.** CMS gives *averages* per DRG; you can't average averages. With the total stored, the Phase 4 measure "Avg Medicare Payment (weighted)" is just `SUM(total) / SUM(discharges)`.
- **Seed loads into `raw` via `load.py`.** Every input, including your hand-made CSV, enters through the same door, as text, then gets cleaned in staging.
- **Checks are SQL queries that return the bad rows.** A check passes when it returns zero rows. `run_sql.py` stops with an error and names the check if any returns rows. Same idea as dbt tests, without dbt.
- **Files run in name order** (`01_…`, `02_…`), so the order is visible in the folder, not hidden in Python.

## The seed you build by hand: `seeds/unc_health_hospitals.csv`
```csv
ccn,hospital_name,relationship,joined_year
340061,UNC Hospitals,Owned,1998
...
```
- **Which hospitals:** every hospital on UNC Health's own website (owned and managed both count). One CCN can cover several campuses (UNC Hospitals includes Hillsborough; Rex includes Holly Springs), so the website's ~20 hospitals become **16 CCNs**.
- **`relationship`** follows UNC Health's audited Annual Report 2022 (Note 1 and Note 9): **Owned** = UNC Health owns or controls it and includes it in its financial statements (5 CCNs); **Managed** = a separate legal entity under a management services agreement (11 CCNs). Earlier sources (Wikipedia, news) used "affiliate" loosely; the audited report shows no hospital in a third category, so `Affiliated` was dropped.
- **`joined_year`** = the year the ownership or management agreement took effect (one rule for every hospital). Report dates first; the UNC website, WUNC (Rex, 2000) or Business North Carolina (Appalachian, 2022) where the report has no date.
- **Not included:** CarolinaEast Medical Center (New Bern) signed a management agreement in May 2021 per the report, but today's UNC Health website doesn't list it, so it's left out. Membership is "as of" the website on 2026-12-06.
- `hospital_name` is only there so the file is readable to you; the join uses `ccn`.

## Steps
1. Create branch `phase-3-transform` and commit this plan.
2. **You:** build `seeds/unc_health_hospitals.csv` and `seeds/county_region.csv` (I'll give the helper query). Can run in parallel with steps 3–6.
3. Extend `pipeline/load.py` to load both seeds into `raw` (DuckDB's `read_csv` with `all_varchar = true`).
4. Write the SQL files (each starts with a 2–3 line comment, uses CTEs):
   - `sql/staging/01_stg_hospital.sql`, `02_stg_inpatient_drg.sql`, `03_stg_unc_health_hospitals.sql`, `04_stg_county_region.sql`
   - `sql/marts/01_dim_hospital.sql`, `02_dim_drg.sql`, `03_fact_inpatient_drg.sql`
   - `sql/checks/` (list below)
5. Write `pipeline/run_sql.py` (~50 lines): create `staging` and `marts` schemas, run staging → marts files in order, run every check, then `COPY marts.<table> TO 'data/marts/<table>.parquet' (FORMAT parquet)`, printing row counts.
6. Write `run_pipeline.py` at the repo root: calls ingest → load → run_sql. A `--skip-ingest` flag reuses the JSON already on disk (the CMS download is ~36 MB and the API has been flaky).
7. **You:** run `python run_pipeline.py --skip-ingest`, then read every SQL file. Ask me about anything you couldn't explain.
8. Add Phase 3 to `docs/INTERVIEW_GUIDE.md` + glossary terms. Status section here.
9. Commit in small steps, push, open the PR. You merge.

## Data quality checks (`sql/checks/`)
| Check | Fails if… |
|---|---|
| `01_unique_keys.sql` | a CCN repeats in `dim_hospital`, a code repeats in `dim_drg`, or a (CCN, DRG) repeats in the fact |
| `02_not_null_keys.sql` | any key column is NULL |
| `03_row_counts.sql` | fact rows ≠ raw inpatient rows (4,459), or hospital/DRG counts don't match their sources |
| `04_totals_reconcile.sql` | total discharges in the fact ≠ the raw total (149,256): nothing lost or doubled in the joins |
| `05_fact_keys_exist.sql` | a fact row's CCN or DRG code is missing from its dimension (no "(Blank)" in Power BI) |
| `06_valid_values.sql` | star rating outside 1–5, discharges < 11, a negative payment, a UNC `relationship` other than Owned/Managed, a `joined_year` outside 1998–this year, or a blank region |
| `07_seed_matches.sql` | a CCN in your UNC seed isn't a real NC hospital, or a county in the region seed has no NC hospital (catches typos) |

## Commands you'll run (PowerShell, from the repo folder)
```powershell
.\.venv\Scripts\Activate.ps1
python run_pipeline.py --skip-ingest
```
Then look at the results yourself in the DuckDB CLI:
```powershell
duckdb data\warehouse.duckdb
```
```sql
SELECT COUNT(*) FROM marts.dim_hospital;          -- expect 122
SELECT hospital_name, SUM(total_discharges) AS discharges
FROM marts.fact_inpatient_drg f JOIN marts.dim_hospital h USING (ccn)
GROUP BY 1 ORDER BY 2 DESC LIMIT 10;               -- top 10 NC hospitals
.quit
```
(Remember `.quit` before rerunning the pipeline: file lock.)

## Files to touch
- `docs/plans/phase-3-transform.md` (this file)
- `seeds/unc_health_hospitals.csv`, `seeds/county_region.csv` (new; I commit the header row, **you** fill in the rows)
- `pipeline/load.py` (add the seed)
- `sql/staging/*.sql`, `sql/marts/*.sql`, `sql/checks/*.sql` (new)
- `pipeline/run_sql.py` (new), `run_pipeline.py` (new)
- `docs/INTERVIEW_GUIDE.md`
- `data/marts/*.parquet` (created by the script; gitignored)

No new Python packages: DuckDB writes Parquet itself.

## How we'll know it worked
- `run_pipeline.py --skip-ingest` finishes, every check prints PASS.
- `data/marts/` holds `dim_hospital.parquet`, `dim_drg.parquet`, `fact_inpatient_drg.parquet`.
- Row counts: 122 / 354 / 4,459; total discharges 149,256.
- Running it twice gives the same result.
- Power BI can read these files: the Parquet connector in Power BI Desktop supports Import from a local file path ([Microsoft Learn: Parquet connector](https://learn.microsoft.com/power-query/connectors/parquet)). We'll actually connect in Phase 4.

## Charlotte vs. Triangle (approved)
Add `seeds/county_region.csv` (county → Charlotte metro / Triangle; everything else becomes Rest of NC) and a `region` column on `dim_hospital`. **You pick the county lists** (a good source is the Census metro area definitions for Charlotte-Concord-Gastonia, Raleigh-Cary and Durham-Chapel Hill). Counties are matched in uppercase, as CMS writes them (`MECKLENBURG`, `MC DOWELL`). A check fails if you list a county that no NC hospital is in, which catches typos.

## Out of scope (later phases)
- Power BI model, relationships and measures (Phase 4).
- Multiple data years or history.
- Making the CCN mapping for the seed automatic.

## What I'll learn
- The staging → marts pattern and why analytics teams split cleaning from modeling.
- Designing a star schema and stating each table's grain.
- Writing data quality checks as SQL, and why a pipeline should fail loudly.
- Why you never average averages (weighted averages).
- How one Python script can orchestrate SQL files in order.

## New terms (to add to the glossary)
| Term | Analogy |
|---|---|
| **Staging layer** | Prep station in a kitchen: wash, peel, label. Nothing is combined yet. |
| **Mart** | The plated dish: built from prepped ingredients, ready to serve to the report. |
| **View vs. table** | A view is a saved recipe that's cooked fresh each time; a table is the meal already cooked and in the fridge. |
| **Grain** | What one row means: "one hospital × one DRG," like one line on an itemized bill. |
| **Seed** | A small reference list you maintain by hand, like a unit's phone list taped by the nurses' station. |
| **Data quality check** | A pre-op checklist: a short list of things that must be true before you proceed. |
| **Orphan record** | A lab result with no matching patient chart. |
| **Weighted average** | A hospital's average length of stay counts each patient, not each unit's average equally. |
| **Cell suppression** | CMS blanks out counts under 11 so no small group of patients can be identified. |

## Decisions (David, 2026-12-04)
1. **UNC Health definition:** owned **plus managed and affiliated** hospitals. Updated 2026-12-06 after research: every hospital on UNC Health's website is either Owned or Managed per its audited annual report, so the seed's `relationship` is `Owned` / `Managed`, plus `joined_year`.
2. **Region column:** yes, in this phase. `seeds/county_region.csv` (`county,region`); counties not listed become "Rest of NC".
3. **`dim_drg`:** yes, add it.

Plan approved.

## Status (2026-12-06)
- **Done:** staging views, marts (`dim_hospital` 122, `dim_drg` 354, `fact_inpatient_drg` 4,459), 7 checks, Parquet export, `run_pipeline.py --skip-ingest`. David researched UNC Health membership and filled both seeds (16 UNC Health CCNs: 5 Owned, 11 Managed; 14 counties in Charlotte metro / Triangle). All 7 checks pass. UNC Health = 15.6% of NC Medicare inpatient discharges. Interview guide updated with Phase 3, a "Concepts explained" section and new glossary terms.
- **In progress:** PR for branch `phase-3-transform`, waiting for David to merge.
- **Next step:** Phase 4 (Serve): load the three Parquet files into Power BI Desktop (Import), build relationships and the starting measures with the powerbi-authoring skill + Power BI MCP, save as `.pbip`. David designs the report pages. New session, starting with the Phase 4 plan.
- **Open questions / notes for Phase 4:**
  - Duke Health Raleigh (CCN 340073) has region "Unknown" (no county in the CMS hospital list; it's in Wake County). Fix with a one-line exception or footnote it.
  - Hospital names keep CMS capitalization ("Unc Hospitals", "Wakemed").
  - Critical access and psychiatric hospitals (e.g. UNC Health Chatham, Cannon) have no rows in the Medicare inpatient file, so they show zero discharges. Footnote in the report.
  - Inpatient data is 2024; star ratings and UNC Health membership are current (2026). Footnote.
  - Franklin County (Raleigh-Cary MSA) is left out of the region seed because no hospital in the data is there; check 07 would flag it.
