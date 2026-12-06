# Interview Guide: NC Hospital Market Snapshot

## 60-second summary
_To write in Phase 5: what I built, why, and what it shows._

## Architecture
Ingest → Store → Transform → Serve
- **Ingest:** Python pulls NC hospital info (CMS API) and Medicare inpatient volume by DRG (CMS CSV) into raw JSON.
- **Store:** Python loads both raw JSON files into a single-file DuckDB database (`raw` schema), every column kept as text.
- **Transform:** SQL files clean the raw text (`staging`), build a star schema (`marts`), run 7 data quality checks, then export the marts as Parquet files for Power BI. One command (`run_pipeline.py`) runs everything.
- **Serve:** _Phase 4_

## How I worked
- Plan → approve → implement → review when needed → PR → merge
- First branch, commit and PR done by hand; agent-assisted after that
- Effort: Opus 5.5 at Medium by default, Low for small tasks, High for reviews (I matched effort to the task)
- Context: a new session per phase, with handoffs written to files so nothing gets lost

## Instructions, skills, MCPs
- CLAUDE.md: my rules for the agent
- powerbi-authoring skill + Power BI MCP: semantic model
- Microsoft Learn MCP: checked Power BI facts against official docs

## Phase notes

### Phase 1: Ingest
**Built**
- `pipeline/ingest.py`: pulls 121 NC hospitals (Hospital General Information API, paged) and 4,459 NC hospital × DRG rows for 2024 (Medicare Inpatient by Provider and Service CSV), saved untouched as JSON in `data/raw/`.

**Decisions**
- Latest inpatient year (2024): the question is about today's market. The lag behind current star ratings is noted for the report.
- Paging loop on the API: stops when a page comes back partly full, so rows are never silently cut off.
- Switched inpatient from the API to the published CSV: the API had a CMS outage (`503 Backend fetch failed`). The CSV has the same columns and the same row counts.
- Save raw data untouched: any later step can be rebuilt from it.
- Join on CCN, not hospital name: CCN 340001 is "Carolinas Medical Center-Northeast" in one dataset and "Atrium Health Cabarrus" in the other.

**Me vs. the agent**
- Me: approved the plan, created the virtual environment, ran the first ingest (which surfaced the 503), decided to wait and rerun instead of adding retry code, then chose the CSV fallback.
- Agent: tested the endpoints, wrote the script, diagnosed the errors (its own test calls helped trip a 30-minute CMS rate limit), wrote the CSV version, ran the later runs and checks.

**Likely question:** "What did you do when the API failed?"
**DRAFT:** The inpatient API started returning 503s. We first guessed the page size was too big, but a smaller page failed the same way, and the error body said "Backend fetch failed", which pointed to an outage on CMS's side. CMS publishes the same dataset as a CSV, so we switched to that and checked that it had the same row counts as the API: 145,879 nationally and 4,459 for NC. The raw JSON came out with the same shape, so nothing downstream had to change.

### Phase 2: Store
**Built**
- `pipeline/load.py`: loads both raw JSON files into `data/warehouse.duckdb` as `raw.hospital_general_info` (121 rows) and `raw.inpatient_provider_drg_2024` (4,459 rows), then checks each table's row count against the file.

**Decisions**
- DuckDB: a real SQL warehouse in one file, with no server to set up. In production the same layers would live in Fabric, Snowflake or SQL Server.
- Every column loaded as text (VARCHAR): the raw layer is an exact copy, codes like DRG `023` keep their leading zero, and type casting happens in readable Phase 3 SQL.
- Listed the columns explicitly: DuckDB's `read_json` guesses types by default and has no "all text" switch (checked in the DuckDB 2.0 docs).
- `CREATE OR REPLACE TABLE`: safe to rerun; a second run gives the same counts, never doubled rows.
- The script fails loudly if a table's row count doesn't match its file.

**Me vs. the agent**
- Me: approved the plan, chose the DuckDB CLI, installed it, ran the load and my first `SELECT COUNT(*)` and `DESCRIBE` queries, and confirmed the counts matched Phase 1.
- Agent: wrote the plan and `load.py`, checked the DuckDB docs, tested the load (including a rerun) on a throwaway database.

**Likely question:** "Why load everything as text instead of the right types?"
**DRAFT:** CMS sends every value as a string, and some of them aren't clean numbers, like "Not Available" for a star rating. If I cast types while loading, one bad value could fail the load or quietly become null, and I'd lose the original. Keeping the raw layer as text means it's an exact copy of what CMS sent, and all the casting and cleaning happens in the Phase 3 SQL, where anyone can read and test it.

### Phase 3: Transform
**Built**
- SQL in three layers: `staging` views (rename columns, convert text to numbers), `marts` tables (`dim_hospital` 122 rows, `dim_drg` 354, `fact_inpatient_drg` 4,459), and 7 checks in `sql/checks/`. `run_sql.py` runs them in order and exports the marts to `data/marts/*.parquet`; `run_pipeline.py` runs ingest → load → transform in one command.
- Two hand-built seeds: `unc_health_hospitals.csv` (16 CCNs, Owned/Managed, year joined) and `county_region.csv` (Charlotte metro / Triangle). Result: UNC Health has **15.6%** of NC Medicare inpatient discharges (23,256 of 149,256); 4 UNC Health hospitals in the Triangle, none in the Charlotte metro.

**Decisions**
- Star schema with a third table, `dim_drg`: gives Power BI a clean DRG slicer and keeps descriptions out of the fact table.
- Duke Health Raleigh (in the inpatient data but not the CMS hospital list) gets its own `dim_hospital` row, so it doesn't show as "(Blank)" in Power BI.
- "Not Available" star ratings become NULL, not 0, so they don't drag averages down; any other unexpected text makes the pipeline fail loudly.
- Store total Medicare payment in the fact, because you can't average averages; Power BI will compute a weighted average (total ÷ discharges).
- Checks are SQL queries that return the bad rows; zero rows = pass. If any check fails, no Parquet files are written.
- UNC Health = every hospital on UNC Health's website; Owned vs. Managed taken from UNC Health's audited annual report (in its financial statements vs. a management services agreement). The website's ~20 hospitals are 16 CCNs, because several campuses bill under one CCN.
- Regions use the federal metro area (MSA) definitions published by the NC Department of Commerce, not the wider combined areas.

**Me vs. the agent**
- Me: approved the plan and made the definition calls (managed hospitals count, add a region column, add `dim_drg`, Owned/Managed instead of a third "Affiliated" category, MSA instead of CSA). Researched UNC Health membership myself (UNC Health websites, news articles, Wikipedia, the 2022 annual report) and brought the sources. Typed both seed files and ran the pipeline until every check passed.
- Agent: wrote all the SQL and Python, tested that each check really fails on bad data, matched hospital names to CCNs, pulled the Owned/Managed details and dates out of the annual report, and suggested the MSA definition.

**Likely question:** "How did you decide which hospitals count as UNC Health?"
**DRAFT:** The CMS data has no health-system column, so I built that list by hand as a seed file. I started from UNC Health's own website, then used its audited annual report to label each hospital: Owned means UNC Health includes it in its financial statements; Managed means it's a separate organization that UNC Health runs under a management services agreement. News articles and Wikipedia used "affiliate" loosely, so I went with the audited report. A check in the pipeline confirms every CCN I typed exists in the CMS data, which catches typos.

### Phase 4: Serve

## Report design choices
_Phase 4: template/theme, filter placement, why each visual._

## If I built this in Fabric
Lakehouse instead of DuckDB, notebooks or pipelines for ingest, Direct Lake instead of Import

## What I learned
Git (local vs. remote, branches, PRs), source control, VS Code, working with an agent

## Concepts explained (for a SQL and Excel background)

**Seed**
- What: a small table I type by hand and save as a CSV in `seeds/`, for facts that no dataset gives me. Here: which hospitals are UNC Health, and which counties make up each region.
- Excel version: a mapping tab you keep next to your data so you can VLOOKUP into it.
- SQL version: a small reference table you `LEFT JOIN` to. In `01_dim_hospital.sql`, a hospital that matches a row in the UNC seed gets `is_unc_health = true`.
- Why a file and not just typed into the SQL: Git tracks every change, the definition is visible in one place, and a check catches typos.
- How I'd say it: "The data had no health-system column, so I maintained that mapping as a seed file and joined it in."

**CSV**
- What: a plain-text table, one row per line, columns separated by commas.
- Excel version: what Excel saves when you pick "CSV" instead of `.xlsx`: values only, no formatting or formulas.
- Watch out: editing in Excel can change the file when it saves (for example, reformatting numbers), so I edit seeds in VS Code.

**Parquet**
- What: a file format for tables, like CSV but stored column by column and compressed. It also saves each column's type (number, text, date).
- Excel version: imagine saving a workbook where each column is stored separately and squeezed, so a tool can read just the 2 columns it needs instead of every row.
- Why we use it: it's the hand-off point from the pipeline to Power BI. Power BI's Parquet connector imports it directly, the files are small, and the types survive (a CSV would make Power BI guess again whether `023` is a number).
- How it's made: one DuckDB command per table, `COPY marts.dim_hospital TO 'data/marts/dim_hospital.parquet' (FORMAT parquet)`.
- How I'd say it: "The warehouse exports each mart as Parquet, a compressed column-based format that keeps data types, and Power BI imports those files."

**Staging and marts (the layers)**
- `raw`: an exact copy of what CMS sent, all text.
- `staging`: one cleaned version of each source: readable column names, real types, "Not Available" turned into NULL. No joins yet.
- `marts`: the tables the report uses, built by joining staging tables into a star schema.
- Why split them: if something is wrong, you can tell which step caused it, and each SQL file does one job.

**View vs. table**
- A view is a saved `SELECT` that runs every time you query it; a table stores the result.
- Staging is views (always current, nothing to refresh); marts are tables (we check and export them).

**Star schema and grain**
- Fact table = one row per event with the numbers (`fact_inpatient_drg`: discharges and payments). Dimensions = the descriptions you filter by (`dim_hospital`, `dim_drg`).
- Grain = what one row means. Fact grain: one hospital × one DRG for 2024. Stating it prevents double counting.

**Data quality checks**
- Each check is a SQL query that returns the rows that break a rule; zero rows = pass.
- Examples: no duplicate keys, totals match the raw data (149,256 discharges), every fact row has a matching hospital and DRG, every seed CCN really exists.
- I tested them by feeding in bad seed rows on purpose and confirming each one failed and named the row.

**Weighted average**
- CMS gives an *average* payment per hospital × DRG. Averaging those averages would count a DRG with 11 patients the same as one with 900.
- So the fact stores total payment (average × discharges), and the report divides total payment by total discharges.

**PBIX vs. PBIP (two ways to save a Power BI file)**
- PBIX: one binary file holding the model, the report and the imported data. Git sees it as a black box: it can tell the file changed, not *what* changed.
- PBIP (Power BI Project): the same work saved as a folder of text files: a `.SemanticModel` folder (tables, relationships, measures), a `.Report` folder (pages, visuals) and a small `.pbip` file that opens them. The imported data stays in `cache.abf`, which `.gitignore` excludes, so only the definitions go to GitHub.
- Excel version: PBIX is a sealed `.xlsx`; PBIP is like saving every tab and every formula as its own text file you can compare line by line.
- Why I chose PBIP: Git shows a readable diff of every model change (a new measure is a few added lines), and the Power BI MCP can work on the files.
- How I'd say it: "I saved the report as a Power BI Project instead of a PBIX, so the model lives in Git as text and every change is reviewable in a pull request."

**TMDL (Tabular Model Definition Language)**
- What: the text format PBIP uses for the semantic model: one `.tmdl` file per table, plus files for relationships and model settings. Readable, indented, YAML-like.
- Example: a measure is just `measure 'Total Discharges' = SUM('Inpatient DRG'[Total Discharges])` with its format string on the next line.
- SQL version: like keeping your `CREATE TABLE` and `CREATE VIEW` scripts in Git instead of only the database file.
- The report side has its own text format, PBIR (JSON, one file per page and visual).
- Source: [Power BI Desktop projects](https://learn.microsoft.com/power-bi/developer/projects/projects-overview), [semantic model folder / TMDL](https://learn.microsoft.com/power-bi/developer/projects/projects-dataset#tmdl-format).

## Glossary
| Term | Analogy |
|---|---|
| **Chat vs. agent** | Chat is asking a colleague for advice. An agent is a colleague who opens the files and does the work while you approve each step. |
| **CLAUDE.md** | The onboarding binder you hand a new teammate: who we are, how we work, the rules. |
| **Skill** | A standard operating procedure (SOP) the agent pulls off the shelf when a task calls for it. |
| **MCP server** | An interpreter. It lets the agent talk to another tool (Power BI, Microsoft Docs) in a standard way, like a USB-C port that fits any device. |
| **Context window** | The agent's whiteboard. It fills up as you work. A new session is a clean whiteboard. |
| **Handoff** | A nurse's shift report: write down the status so the next shift picks up without missing anything. |
| **Repo (local vs. remote)** | Your laptop copy vs. the shared copy on GitHub, like a file on your desktop vs. on SharePoint. |
| **Commit** | A save point in a video game. You can always go back to it. |
| **Branch** | A working draft copy. Experiment freely without touching the official version. |
| **Pull request (PR)** | Asking for sign-off before your draft becomes the official version. |
| **API** | A restaurant waiter: you place an order (request) and the kitchen sends back the data. |
| **Ingest → store → transform → serve** | Groceries delivered → pantry → prep and cook → plated and served. |
| **DuckDB** | A database in a single file, like an Excel file you can query with SQL. No server needed. |
| **Parquet** | A compressed CSV organized by column, so it's smaller and faster to read. |
| **Import vs. Direct Lake** | Import photocopies the data into Power BI. Direct Lake (Fabric) reads it in place with no copy. |
| **Star schema** | Fact table = the receipts (discharges, payments). Dimensions = the labels on them (which hospital, which DRG). |
| **JSON** | A labeled form: every value has a field name next to it, like "Name: ___, DRG: ___". |
| **Pagination** | A pharmacy filling a big order in boxes of 500; you keep asking for the next box until one comes back partly full. |
| **Query parameters** | The checkboxes on a lab requisition: they tell the API exactly what you want (state = NC, 500 rows, start at row 0). |
| **Virtual environment (.venv)** | A dedicated supply cart for one unit: this project's Python packages don't mix with any other project's. |
| **requirements.txt** | The shopping list that lets anyone restock that cart exactly the same way. |
| **CCN** | The hospital's Medicare ID number, like an MRN for a facility. It stays the same when the name changes. |
| **Raw layer** | Keeping the original lab sample: whatever you do later, you can always go back to it. |
| **HTTP status codes (503, 429)** | A phone call's outcome: 503 = "the office is closed right now", 429 = "you've called too many times, try later". |
| **Rate limit** | A pharmacy's "one refill per visit" rule: the server caps how often one caller can ask. |
| **Schema** | A folder inside the database. `raw` holds the untouched deliveries; `staging` and `marts` (Phase 3) hold the prepped versions. |
| **VARCHAR** | A text column. Like formatting an Excel column as Text so `023` doesn't turn into `23`. |
| **Idempotent (safe to rerun)** | Restocking a supply cart to its par level: do it twice and you still have the right count, not double. |
| **`read_json`** | DuckDB's built-in reader: you point it at a file and query it like a table. |
| **Database connection** | Picking up the phone to the database: open the line, send SQL, hang up. |
| **File lock** | A patient chart checked out to one clinician: others can't write in it until it's returned. |
| **CLI (command-line tool)** | Ordering by typing at the counter instead of using a menu screen: you type commands, it answers in text. |
| **Seed** | A small reference list you maintain by hand, like a unit's phone list taped by the nurses' station. |
| **CSV** | A table written as plain text: one line per row, commas between columns. |
| **Staging layer** | The prep station in a kitchen: wash, peel, label. Nothing is combined yet. |
| **Mart** | The plated dish: built from prepped ingredients, ready to serve to the report. |
| **View vs. table** | A view is a recipe cooked fresh each time; a table is the meal already cooked and in the fridge. |
| **Grain** | What one row means: "one hospital × one DRG", like one line on an itemized bill. |
| **Data quality check** | A pre-op checklist: a short list of things that must be true before you proceed. |
| **Orphan record** | A lab result with no matching patient chart. |
| **Weighted average** | A hospital's average length of stay counts each patient, not each unit's average equally. |
| **Cell suppression** | CMS blanks out counts under 11 so no small group of patients can be identified. |
| **Owned vs. managed hospital** | Owning the building vs. being hired to run it: a managed hospital keeps its own board and owner but UNC Health runs day-to-day operations under a management services agreement. |
| **MSA (metro area)** | The federal government's official "city plus its commuter counties", like a hospital's primary service area drawn by the Census. |
| **Critical access hospital** | A small rural hospital (25 beds or fewer) paid differently by Medicare, so it doesn't appear in this inpatient dataset. |
| **PBIX vs. PBIP** | A sealed binder vs. the same binder with every page as a separate document in a shared folder, so you can see which page changed. |
| **TMDL** | The model's recipe written out in plain text: tables, relationships and measures you can read and compare. |

## Likely questions
- Walk me through a SQL transform.
- What did the agent do vs. what did you do?
- What went wrong, and how did you fix it?
- How would you handle data with patient information?

## Demo outline (5 minutes)
1. The question and why it matters to a health system (30 sec)
2. Architecture diagram (1 min)
3. One SQL file, explained (1 min)
4. The report, live: layout, filters, why these visuals (2 min)
5. What I learned and how I worked with the agent (30 sec)
