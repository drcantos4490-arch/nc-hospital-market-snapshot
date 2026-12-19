# NC Hospital Market Snapshot

**Which North Carolina hospitals handle the most Medicare inpatient volume, for which conditions, and how do they compare on CMS quality ratings? Where do UNC Health hospitals fit?**

An end-to-end analytics project built on public CMS data: Python pulls the data, a DuckDB warehouse stores it, SQL cleans and models it into a star schema, and a Power BI report answers the question. One command rebuilds everything.

`Python` · `SQL` · `DuckDB` · `Parquet` · `Power BI (DAX, PBIP)` · `Git / GitHub`

---

## Key findings (2024 Medicare inpatient data)

- **UNC Health handles 15.6% of NC's Medicare inpatient discharges** (23,256 of 149,256) across 78 hospitals that report inpatient data.
- **UNC Health leads the Triangle at 39.5%**, more than Duke's three hospitals combined (35.7%). It has **no hospital in the Charlotte metro**, which is Atrium and Novant territory.
- **Volume is concentrated:** the 10 largest hospitals handle about 48% of all discharges.
- **UNC Health's volume sits at well-rated hospitals:** 81% of its discharges are at 4- or 5-star hospitals, compared with 51% for all other NC hospitals.
- **Possible gaps by condition:** UNC Health's share is a steady 15–17% for the most common conditions (sepsis, heart failure, pneumonia), but lower in cardiac care: 4.6% of arrhythmia stays (DRG 310) and 8.4% of bypass surgery (DRG 236).

> These are descriptive findings from one year of Medicare fee-for-service claims, not a full market-share study. See [Limitations](#limitations).

## The report

Two pages, each answering half of the question. Three dropdown filters (Region, Hospital type, Condition) sit in the same spot on both pages.

| Page | Question | Visuals |
|---|---|---|
| **Market overview** | Who has the volume, and where does UNC Health fit? | Headline numbers · 15 largest hospitals (UNC Health highlighted) · UNC Health share by region · 10 most common conditions with UNC Health's share of each |
| **Hospital comparison** | Does volume line up with quality, and how do UNC Health hospitals compare? | Star rating vs. discharges (one dot per hospital) · Star-rating mix of UNC Health vs. everyone else · Every hospital side by side |

**[Download the report as a PDF](docs/NC_Hospital_Market_Snapshot.pdf)**

**Market overview**

![Market overview page: headline numbers, the 15 largest hospitals, UNC Health share by region, and the 10 most common conditions](docs/images/market-overview.png)

**Hospital comparison**

![Hospital comparison page: star rating vs. discharges, star-rating mix by group, and a table of every hospital](docs/images/hospital-comparison.png)

Design rules: one highlight color (UNC Health in blue, everyone else gray), titles that state the question or the finding, and caveats in a footnote on every page. The reasoning behind each visual is in the [interview guide](docs/INTERVIEW_GUIDE.md#report-design-choices). Page background: "Crystal Mint" by Bas from How to Power BI.

## How it works

```mermaid
flowchart LR
    A["CMS APIs and CSV<br/>(public data)"] -->|Python + requests| B["data/raw/<br/>raw JSON"]
    B -->|load.py| C[("DuckDB warehouse<br/>raw → staging → marts")]
    S["seeds/<br/>hand-built CSVs"] --> C
    C -->|SQL checks pass| D["data/marts/<br/>Parquet files"]
    D -->|Import| E["Power BI<br/>semantic model + report"]
```

| Step | Tool | What happens |
|---|---|---|
| **Ingest** | Python, `requests` | Pulls NC hospitals (paged API) and NC hospital × DRG inpatient rows (CSV), and saves them untouched as JSON. |
| **Store** | DuckDB | Loads the raw files into a `raw` schema, every column as text, so the raw layer is an exact copy of what CMS sent. |
| **Transform** | SQL | `staging` views rename columns and set types. `marts` tables build a star schema. 7 data quality checks must pass before Parquet files are exported. |
| **Serve** | Power BI Desktop | Imports the Parquet files into a semantic model with 7 DAX measures. Saved as a Power BI Project (PBIP), so the model and report are text files in Git. |

## Data model

A star schema: one fact table of discharges and payments, and two dimension tables to filter by.

```mermaid
erDiagram
    HOSPITAL ||--o{ INPATIENT_DRG : "CCN"
    DRG ||--o{ INPATIENT_DRG : "DRG code"
    HOSPITAL {
        text ccn PK
        text hospital_name
        text region
        int star_rating
        bool is_unc_health
    }
    DRG {
        text drg_code PK
        text drg_description
    }
    INPATIENT_DRG {
        text ccn FK
        text drg_code FK
        int total_discharges
        decimal total_medicare_payment
    }
```

- **Grain:** one row per hospital × DRG for 2024 (4,459 rows).
- **Key measures:** Total Discharges, Avg Medicare Payment (total payment ÷ discharges, a weighted average, never an average of averages), Share of NC Discharges, Share of Region Discharges, UNC Health Share.

## Data quality

- **7 SQL checks** run on every build: unique keys, no missing keys, row counts, totals that reconcile with the raw data (149,256 discharges), every fact row matching a hospital and a DRG, valid values, and seed rows that match real CMS hospitals. Each check returns the rows that break a rule; if any rows come back, nothing is exported.
- Every check was tested by feeding it bad data on purpose.
- Every Power BI measure was checked against the same number computed in SQL.

## Key decisions

- **Join on CCN (Medicare ID), not hospital name:** names differ between the two CMS datasets and change after mergers.
- **Raw layer kept as text:** CMS sends values like "Not Available"; casting happens in readable, tested SQL rather than at load time.
- **UNC Health membership built by hand** (`seeds/unc_health_hospitals.csv`): CMS has no health-system field. The list of 16 CCNs comes from UNC Health's website and audited annual report, with each hospital labeled Owned or Managed.
- **Regions from federal metro areas (MSAs):** Charlotte metro, Triangle and Rest of NC, so "regional share" has a standard definition.
- **Import mode in Power BI:** the data is small and changes once a year, so a copy inside Power BI is fastest and simplest.
- **PBIP instead of PBIX:** every change to the model or report shows up as a readable diff in a pull request.

## Data sources

All data is public and aggregated by CMS. No patient-level data is used.

| Source | Used for |
|---|---|
| [CMS Hospital General Information](https://data.cms.gov/provider-data/dataset/xubh-q36u) | Hospital type, ownership, emergency services, overall star rating |
| [CMS Medicare Inpatient Hospitals – by Provider and Service](https://data.cms.gov/provider-summary-by-type-of-service/medicare-inpatient-hospitals/medicare-inpatient-hospitals-by-provider-and-service) (data year 2024) | Discharges and Medicare payments by hospital and DRG |
| `seeds/unc_health_hospitals.csv`, `seeds/county_region.csv` | UNC Health membership and county-to-region mapping (built by hand) |

## Limitations

- **Medicare fee-for-service only:** no Medicare Advantage, commercial or Medicaid patients, so this is not total market share.
- **Timing:** discharges are from 2024; star ratings and UNC Health membership are current.
- **Small counts hidden:** CMS removes any hospital × DRG with fewer than 11 discharges, so totals slightly undercount.
- **Not every hospital appears:** critical access and psychiatric hospitals often have no rows in this dataset (78 of 122 NC hospitals have inpatient data).
- **Payment differences reflect case mix:** an academic medical center treats more complex cases, so a higher payment per stay doesn't mean less efficient.

## Run it yourself

Requires Python 3.13 and, for the report, Power BI Desktop (free, Windows). In PowerShell:

```powershell
git clone https://github.com/drcantos4490-arch/nc-hospital-market-snapshot.git
cd nc-hospital-market-snapshot
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python run_pipeline.py
```

`run_pipeline.py` downloads the CMS data, loads it into `data/warehouse.duckdb`, runs the SQL and checks, and writes Parquet files to `data/marts/`. Use `python run_pipeline.py --skip-ingest` to rebuild from data already downloaded.

To open the report: open `powerbi/NC Hospital Market Snapshot.pbip` in Power BI Desktop, go to **Transform data → Edit parameters**, set `MartsFolder` to your `data\marts\` folder (with the trailing backslash), then select **Refresh**.

## Repo layout

```
pipeline/            ingest.py, load.py, run_sql.py
sql/staging/         clean and rename the raw tables
sql/marts/           dim_hospital, dim_drg, fact_inpatient_drg
sql/checks/          data quality checks
seeds/               hand-built CSVs (UNC Health hospitals, county regions)
powerbi/             Power BI Project: semantic model (TMDL) and report (PBIR)
docs/plans/          one plan per phase, written before any code
docs/INTERVIEW_GUIDE.md   decisions, design choices and concepts, phase by phase
run_pipeline.py      one command runs everything
```

## How I built it

I built this as a portfolio project for healthcare strategy analytics, working with an AI coding agent (Claude Code) the way I'd work with a teammate:

- **Plan first:** each phase started with a written plan in [`docs/plans/`](docs/plans/) that I reviewed and approved before any code.
- **One branch and pull request per phase,** reviewed and merged by me.
- **My part:** choosing the question and the story, the business definitions (which hospitals count as UNC Health, how regions are drawn), researching UNC Health membership, building the seed files, and every design decision. The agent built a first version of the report pages; I reworked them in Power BI Desktop to produce the final ones.
- **The agent's part:** writing most of the Python and SQL, testing the checks, building the first version of the semantic model and report pages, and checking Power BI facts against Microsoft's documentation.

The [interview guide](docs/INTERVIEW_GUIDE.md) records, phase by phase, what was built, why, and who did what.

---

*David Cantos · MS Data Science & Business Analytics, UNC Charlotte*
