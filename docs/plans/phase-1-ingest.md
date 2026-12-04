# Phase 1: Ingest

## Goal
Pull North Carolina data from two public CMS sources with one Python script and save the raw responses as JSON in `data/raw/`. No cleaning yet; the raw files should match what CMS sent us.

## Data sources (endpoints tested on 2026-12-04)

| | Hospital General Information | Medicare Inpatient Hospitals – by Provider and Service |
|---|---|---|
| Source | Provider Data Catalog API (`xubh-q36u`) | Published **CSV file**, all states, data year **2024** (latest). Changed from the API; see below |
| URL | `https://data.cms.gov/provider-data/api/1/datastore/query/xubh-q36u/0` | `https://data.cms.gov/sites/default/files/2026-04/828defb5-c9e6-4442-8c1b-f27bc0799daf/MUP_INP_RY26_P03_V10_DY24_PrvSvc.CSV` |
| NC filter | `conditions[0][property]=state`, `conditions[0][value]=NC` (the API filters) | Python keeps rows where `Rndrng_Prvdr_State_Abrvtn = NC` |
| Paging | `limit` + `offset`, 500 rows per page | None: one ~36 MB download (145,879 rows) |
| NC rows today | **121** hospitals | **4,459** hospital × DRG rows |
| Key fields | `facility_id`, `facility_name`, `hospital_type`, `hospital_ownership`, `hospital_overall_rating`, `countyparish` | `Rndrng_Prvdr_CCN`, `DRG_Cd`, `DRG_Desc`, `Tot_Dschrgs`, `Avg_Mdcr_Pymt_Amt` |
| Saved as | `data/raw/hospital_general_info.json` | `data/raw/inpatient_provider_drg_2024.json` |

**What I found while testing:**
- **The join key is the CCN, not the name.** `facility_id` and `Rndrng_Prvdr_CCN` are the same 6-digit Medicare ID (CMS Certification Number). Names don't match: CCN 340001 is "CAROLINAS MEDICAL CENTER-NORTHEAST" in one file and "Atrium Health Cabarrus" in the other. We'll join on CCN in Phase 3.
- **The inpatient data lags.** The newest year is 2024 (released April 2026), while star ratings are current (Nov 2026). Worth one sentence in the report.
- **Inpatient switched from the API to the CSV file (changed during the run).** The inpatient data API (`data-api/v1/dataset/690ddc6c-…/data`) returned `503 Backend fetch failed`, a CMS server outage. It failed at 5,000 and at 1,000 rows per page, so page size wasn't the cause. My test calls while diagnosing also tripped the CMS rate limit (`429 Too Many Requests`) for about 30 minutes. CMS publishes the same data as a CSV with identical column names; the CSV has the same 145,879 rows nationally and 4,459 NC rows that the API reported. The saved JSON has the same shape either way, so Phase 2 doesn't change.
- **Trade-off:** we download every state (~36 MB) to keep about 3% of it. Fine for one state and one year; if we needed many years, the API (once it works) would be lighter.
- **One hospital doesn't match (for Phase 3).** 77 of the 78 NC hospitals in the inpatient data are in the hospital list. The exception is CCN 340073, Duke Health Raleigh Hospital: 530 of 149,256 NC discharges (0.4%), with no star rating. Phase 3 should keep its rows (a LEFT JOIN from the fact table) rather than drop them silently.

## Steps
1. Create branch `phase-1-ingest` and commit this plan.
2. Create the virtual environment and `requirements.txt` (just `requests`).
3. Write `pipeline/ingest.py`:
   - `fetch_all_pages(url, params, page_size)`: ask for a page, add its rows to a list, move `offset` forward, and stop when a page comes back with fewer rows than `page_size`.
   - `fetch_hospitals()`: sets the NC filter and calls `fetch_all_pages`.
   - `fetch_inpatient()`: downloads the CSV, reads it with Python's built-in `csv` module, and keeps the NC rows.
   - Save each result to `data/raw/*.json` (creates the folder if needed).
   - Print the pages fetched and row counts for each source.
   - Use a request timeout and `raise_for_status()`, so a failed call stops the script with a clear error instead of saving a half-empty file.
4. You run it (commands below) and check the counts.
5. Start `docs/INTERVIEW_GUIDE.md` from the template, fill in Phase 1, add new glossary terms.
6. Commit in small steps, push, open the PR. You merge.

**Commands you'll run (PowerShell, from the repo folder):**
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python pipeline\ingest.py
```

## Files to touch
- `docs/plans/phase-1-ingest.md` (this file)
- `requirements.txt` (new)
- `pipeline/ingest.py` (new, ~60 lines)
- `docs/INTERVIEW_GUIDE.md` (new, from the template)
- `data/raw/*.json` (created by the script; gitignored, never committed)

## How we'll know it worked
- The script finishes without errors and prints about **121** hospitals and **4,459** inpatient rows. (Counts may shift slightly if CMS updates the data.)
- Both JSON files exist in `data/raw/` and open in VS Code as a list of records.
- Every record has `state` / `Rndrng_Prvdr_State_Abrvtn` = `NC`.
- `git status` does not show anything under `data/`.

## Out of scope (later phases)
- Loading into DuckDB (Phase 2), cleaning types and renaming columns (Phase 3).
- Older years of inpatient data. One year keeps it simple; we could add a trend later.
- Retries and logging frameworks. If a call fails, you rerun the script.

## What I'll learn
- How a REST API call works: URL + parameters in, JSON out.
- Pagination: why APIs return data in pages and how a loop collects them.
- Virtual environments and `requirements.txt`.
- Why raw data is saved untouched before any transform (you can always rebuild from it).

## New terms (to add to the glossary)
| Term | Analogy |
|---|---|
| **JSON** | A labeled form: every value has a field name next to it, like "Name: ___, DRG: ___". |
| **Pagination** | A pharmacy filling a big order in boxes of 500; you keep asking for the next box until one comes back partly full. |
| **Query parameters** | The checkboxes on a lab requisition: they tell the API exactly what you want (state = NC, 500 rows, start at row 0). |
| **Virtual environment (.venv)** | A dedicated supply cart for one unit: this project's Python packages don't mix with any other project's. |
| **requirements.txt** | The shopping list that lets anyone restock that cart exactly the same way. |
| **CCN** | The hospital's Medicare ID number, like an MRN for a facility. It stays the same when the name changes. |
| **Raw layer** | Keeping the original lab sample: whatever you do later, you can always go back to it. |

## Status (2026-12-04)
- **Done:** `pipeline/ingest.py` saves 121 NC hospitals and 4,459 NC inpatient rows (2024) to `data/raw/`; checks passed (all rows NC, `data/` not tracked by git). Interview guide started with Phase 1.
- **In progress:** PR for branch `phase-1-ingest`, waiting for David to merge.
- **Next step:** Phase 2 (Store), loading both JSON files into DuckDB `raw` tables. New session, starting with the Phase 2 plan.
- **Open questions:** Phase 3 must handle CCN 340073 (Duke Health Raleigh Hospital), which has inpatient rows but no hospital-list entry. Optionally switch inpatient back to the API once CMS fixes it; not needed.
