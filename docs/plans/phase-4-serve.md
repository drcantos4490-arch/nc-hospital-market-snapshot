# Phase 4: Serve

## Goal
Load the three Parquet files from Phase 3 into Power BI Desktop (Import mode), build the semantic model with the powerbi-authoring skill and the Power BI MCP: relationships, measures and formatting. Save it as a `.pbip` project in `powerbi/`. **David designs the report pages and visuals.** The finished report answers the question: who handles the most Medicare inpatient volume in NC, for which DRGs, how they compare on star ratings, and where UNC Health fits.

## Starting point (checked 2026-12-06)
- `data/marts/`: `dim_hospital.parquet` (122 rows), `dim_drg.parquet` (354), `fact_inpatient_drg.parquet` (4,459). All 7 checks pass.
- Numbers to check Power BI against (from DuckDB):

| Number | Value |
|---|---|
| Total discharges | 149,256 |
| Total Medicare payment | $2,028,382,664 |
| Avg Medicare payment (weighted) | $13,589.96 |
| UNC Health share of discharges | 15.6% |
| Hospitals with inpatient data | 78 |

## The model

```
  Hospital (122)                        DRG (354)
  ccn  ─────── 1 ──┐              ┌── 1 ─────── drg_code
                   ▼              ▼
              Inpatient DRG (4,459)
              ccn, drg_code, discharges, payments, measures
```

- **3 tables**, renamed for report readers: `dim_hospital` → **Hospital**, `dim_drg` → **DRG**, `fact_inpatient_drg` → **Inpatient DRG**. Column names get friendly names too ("Hospital Name", "Star Rating").
- **2 relationships**, both one-to-many, single direction (dimension filters fact). Microsoft recommends this star shape and avoiding bi-directional filters. ([star schema](https://learn.microsoft.com/power-bi/guidance/star-schema), [relationships](https://learn.microsoft.com/power-bi/transform-model/desktop-relationships-understand), [bi-directional guidance](https://learn.microsoft.com/power-bi/guidance/relationships-bidirectional-filtering))
- **Hidden in the fact:** the key columns (`ccn`, `drg_code`; you slice by the dimension instead) and the three `avg_*` columns (averages can't be summed; the measures do it right).
- **Data categories** on City, County, Zip so a map visual knows what they are.
- **No date table.** All inpatient data is one year (2024), so there is nothing to slice by time.

## Measures (DAX)
All on the **Inpatient DRG** table. `DIVIDE` instead of `/` so a zero denominator returns blank instead of an error ([DIVIDE guidance](https://learn.microsoft.com/dax/best-practices/dax-divide-function-operator)).

| Measure | DAX | Format | What it means |
|---|---|---|---|
| Total Discharges | `SUM('Inpatient DRG'[Discharges])` | 0,0 | Medicare inpatient stays |
| Total Medicare Payment | `SUM('Inpatient DRG'[Medicare Payment])` | $0,0 | What Medicare paid in total |
| Avg Medicare Payment | `DIVIDE([Total Medicare Payment], [Total Discharges])` | $0,0 | Weighted average per stay (why we stored the total in Phase 3) |
| Share of NC Discharges | `DIVIDE([Total Discharges], CALCULATE([Total Discharges], REMOVEFILTERS(Hospital)))` | 0.0% | This hospital's slice of all NC discharges **for the DRGs selected** = market share |
| UNC Health Share | `DIVIDE(CALCULATE([Total Discharges], KEEPFILTERS(Hospital[Is UNC Health] = TRUE())), [Total Discharges])` | 0.0% | Of the discharges in the current selection (region, DRG, hospital type), the share at UNC Health hospitals |
| Hospital Count | `DISTINCTCOUNT('Inpatient DRG'[ccn])` | 0 | Hospitals with at least one reported DRG |
| Share of Region Discharges | `DIVIDE([Total Discharges], CALCULATE([Total Discharges], REMOVEFILTERS(Hospital), VALUES(Hospital[Region])))` | 0.0% | Market share **within the region** (added after page design review: "Duke has 28% of the Triangle") |

`REMOVEFILTERS` inside `CALCULATE` is Microsoft's recommended way to compute a "% of total" denominator ([CALCULATE examples](https://learn.microsoft.com/dax/calculate-function-dax#examples), [REMOVEFILTERS](https://learn.microsoft.com/dax/removefilters-function-dax)).

## Steps

| # | Who | Step |
|---|---|---|
| 1 | Claude | Commit this plan on branch `phase-4-serve` (already created from `main`). |
| 2 | Claude | Small SQL fixes, only the ones you approve below (decisions 1–2), then rerun `python run_pipeline.py --skip-ingest` so checks pass and the Parquet files update. |
| 3 | **David** | In Power BI Desktop: **Get data → Parquet**, load the three files, then **File → Save as → Power BI Project (.pbip)** into `powerbi/` as `NC Hospital Market Snapshot.pbip`. I'll give you the exact clicks. ([Parquet connector](https://learn.microsoft.com/power-query/connectors/parquet), [save as project](https://learn.microsoft.com/power-bi/developer/projects/projects-overview#save-as-a-project)) |
| 4 | Claude | Connect the Power BI MCP to the open file. Add a Power Query parameter `MartsFolder` so the three queries read from one folder path instead of three hard-coded paths ([parameters](https://learn.microsoft.com/power-query/power-query-query-parameters)). |
| 5 | Claude | Rename tables/columns, create the 2 relationships, hide columns, set data categories and formats. |
| 6 | Claude | Create the 6 measures, then run DAX queries through the MCP and compare to the table above. Every number must match. |
| 7 | **David** | Save in Power BI Desktop. Look at the diff in VS Code's Source Control panel: the model is readable text (TMDL). Commit point. |
| 8 | **David** | Design the report pages. Claude suggests ideas only if asked. |
| 9 | Claude | Interview guide (Phase 4 notes, report design choices, glossary), `## Status`, PR. |

## Files to touch
- `docs/plans/phase-4-serve.md` (this file)
- `powerbi/` (new): `NC Hospital Market Snapshot.pbip`, `.SemanticModel/` (TMDL text files), `.Report/`. `.gitignore` already excludes `cache.abf` and `localSettings.json`, so **no data gets committed**, only the model definition.
- `sql/marts/01_dim_hospital.sql` (decisions 1–2)
- `docs/INTERVIEW_GUIDE.md`

## How we'll know it worked
- The model view shows the star: 2 one-to-many relationships, single direction, no "(Blank)" hospital or DRG in a table visual.
- DAX query results match the DuckDB numbers above exactly.
- `powerbi/` is committed and `git status` shows no `cache.abf`.
- Closing and reopening the `.pbip` works, and **Refresh** picks up new Parquet files after a pipeline run.
- The report answers the question, with footnotes for the known gaps (below).

## Footnotes the report needs (from Phase 3)
- Inpatient data is **2024**; star ratings and UNC Health membership are **current (2026)**.
- CMS hides hospital × DRG cells with **fewer than 11 discharges**, so totals undercount slightly.
- Critical access and psychiatric hospitals (e.g. UNC Health Chatham) have **no rows** in the Medicare inpatient file.
- 31 hospitals have **no star rating** ("Not Available" → blank, not 0).

## What I'll learn
- How Import mode works: Power BI copies the Parquet data into its own engine; **Refresh** recopies it.
- Semantic model vs. report: the model (tables, relationships, measures) is shared; pages are just views of it.
- DAX measures and **filter context**: the same measure gives a different number in each cell because each cell filters the data differently. `CALCULATE` + `REMOVEFILTERS` changes those filters on purpose.
- PBIP/TMDL: the model saved as text, so Git shows a readable diff of every change.

## Decisions (approved by David, 2026-12-06)
1. **Duke Health Raleigh (CCN 340073) region:** it isn't in the CMS hospital list, so it had no county and region "Unknown". Fixed in SQL with one documented override (county = WAKE → Triangle), since transformations belong in SQL.
2. **Health system slicer:** add a text column `health_system_group` = "UNC Health" / "Other" to `dim_hospital`; it reads better in a slicer than TRUE/FALSE. A full system list (Atrium, Novant, Duke, ECU Health…) would need a new hand-built seed: a later extra, not now.
3. **Friendly names:** rename tables and columns in Power BI ("Hospital Name" instead of `hospital_name`). The SQL and Parquet keep snake_case. Hidden fact columns became `Discharges`, `Medicare Payment` and `CMS Avg …`, because a measure can't share a name with a column in its table (`Total Discharges` is the measure).
4. **Power BI MCP license:** David accepted the MCP's EULA when it asked on first use.
5. **`KEEPFILTERS` in UNC Health Share:** without it, a slicer set to "not UNC Health" would be overwritten and the measure would still show UNC's share. With it, that selection correctly shows blank.
6. **Unique hospital names (found during page design):** WakeMed Raleigh and WakeMed Cary were both "Wakemed", so a visual by name merged them into one bar. Fixed in `01_dim_hospital.sql` (add the city when a name repeats) and guarded by a new duplicate-name test in check 01, which failed before the fix and passes after.

## Not in this phase
- Publishing beyond Power BI Desktop (see "Sharing the report" in the interview guide).
- Publishing to the Power BI service / Fabric.
- Row-level security, date tables, calculation groups.

## Status (2026-12-06)
**Done**
- Model: 3 tables, 2 relationships, 7 measures, `MartsFolder` parameter, friendly names, hidden raw columns. Every measure matches DuckDB.
- SQL fixes: Duke Health Raleigh region, unique WakeMed names (with a check).
- Report: at David's request, Claude built a first version of both pages (**Market overview**, **Hospital comparison**) and reviewed them with screenshots in Desktop.
- Interview guide: Phase 4 notes, report design choices, screen-share walkthrough, sharing options, model concepts. README written for interviewers.

**In progress**
- David is rebuilding both pages by hand to learn Power BI (`Page 1` with the Crystal Mint background; `Page 2` is empty).

**Next steps**
- Finish the hand-built pages on a new branch from `main`, then delete or keep Claude's draft pages.
- Add screenshots of the final pages to the README.
- Fill in the template's source in the interview guide.

**Open questions**
- Sync the slicers across pages, or keep them page by page?
- Clean up CMS name casing ("Ecu Health", "Unc Hospitals") in SQL?
