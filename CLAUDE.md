# CLAUDE.md — NC Hospital Market Snapshot

## Who I am
- I'm David, an MS Data Science & Business Analytics student at UNC Charlotte.
- I'm strong in SQL and Excel, still learning Power BI, and a beginner in Python.
- I'm new to Git, GitHub, VS Code and agent-based development.
- This is a portfolio project for a UNC Health Strategy Analytics internship. **I have to be able to explain every part of it in an interview**, so favor clarity over cleverness.
- My machine: Windows, PowerShell, VS Code, Power BI Desktop. Give PowerShell commands.
- `private/` (gitignored) holds my resume, cover letter, the job posting and my interview guide. Use them to tailor the interview guide and resume bullets. **Never copy my phone, email or address into any committed file, and never remove `private/` from `.gitignore`.**

## The project
**Question:** Which North Carolina hospitals handle the most Medicare inpatient volume, for which conditions (DRGs), and how do they compare on CMS quality ratings? Where do UNC Health hospitals fit?

**Pipeline:** ingest → store → transform → serve

| Phase | Tool | Output |
|---|---|---|
| Ingest | Python + `requests` | raw JSON in `data/raw/` |
| Store | DuckDB (`data/warehouse.duckdb`) | `raw` schema tables |
| Transform | SQL files run by DuckDB | `staging` and `marts` schemas, Parquet exports in `data/marts/` |
| Serve | Power BI Desktop, Import mode, saved as `.pbip` | report in `powerbi/` |

**Data sources (public, no API key; confirm the endpoints in the Phase 1 plan):**
- CMS Hospital General Information (Provider Data Catalog, dataset `xubh-q36u`): hospital type, ownership, overall star rating.
- CMS Medicare Inpatient Hospitals – by Provider and Service (data.cms.gov data API): discharges and payments by hospital and DRG. Responses are paged, with a maximum of 5,000 rows per page.
- `seeds/unc_health_hospitals.csv`: a list I build by hand that flags UNC Health hospitals.

**Repo layout**
```
pipeline/            Python: ingest.py, load.py, run_sql.py
sql/staging/         clean and rename raw tables
sql/marts/           dim_hospital, fact_inpatient_drg
sql/checks/          data quality checks (row counts, nulls, unique keys)
seeds/               hand-made CSVs
private/             gitignored: resume, cover letter, job posting
data/                gitignored; rebuilt by the pipeline
powerbi/             .pbip project
docs/plans/          one plan per phase
private/INTERVIEW_GUIDE.md
run_pipeline.py      one command runs everything
```

## How we work
1. **Plan first.** Before writing code for a phase, write `docs/plans/phase-N-<name>.md`. Keep it short: goal, steps, files to touch, how we'll know it worked, and what I'll learn. Wait for my OK.
2. **Implement on a branch.** Use one branch per phase (`phase-1-ingest`, and so on), commit small steps with clear messages, then open a PR.
3. **Review only when I ask.** I'll say "review the plan" or "review this" when something looks off or I don't understand it. When I do, check correctness and simplicity, and ask whether I could explain it. Don't review automatically.
4. **I merge every PR myself.** Never merge for me.
5. **Handoffs.** When I say "handoff" (or at the end of a phase), update the current plan file with a `## Status` section (done / in progress / next step / open questions) and commit it. A new session must be able to pick up from the files alone. If the conversation gets long or you lose track of earlier decisions, tell me and suggest a new session.

## Teaching rules
- **The first time is manual.** The first time I create a branch, commit, push, open a PR or merge, explain it in 2–3 sentences and give me the exact command or click, then let me do it. After that, do it yourself and tell me in one line what you did.
- **Explain after each phase.** Summarize what we built in plain language, the way you'd explain it to a SQL-strong analyst who is new to Python.
- **Every SQL file starts with a 2–3 line comment** saying what it does and why. Use CTEs and readable names.
- If I say "explain", slow down and teach. Otherwise keep moving.
- **New concept = one-line analogy.** The first time a new term comes up, give a plain-English analogy (everyday or healthcare examples work best). Then add it to the Glossary in `private/INTERVIEW_GUIDE.md`. Start from the glossary in `docs/PROJECT_PLAN.md`.

## Build rules
- **Keep it simple.** Use the Python standard library, `requests` and `duckdb`. Add pandas only if it's truly needed. No dbt, no orchestration tools, no frameworks.
- **Transformations happen in SQL**, not in pandas.
- **Use a virtual environment** (`.venv`) and keep `requirements.txt` current.
- **Use public CMS data only.** Never use real patient data.
- **Verify Microsoft facts.** For anything about Power BI, DAX, Power Query, PBIP or Fabric, check the Microsoft Learn MCP and link the page in the plan. Don't guess.
- **Power BI:** use the `powerbi-authoring` skill and the Power BI MCP for the semantic model (relationships, measures, formatting). **I design the report pages and visuals myself.** Suggest ideas, but only build pages if I ask.

## Interview guide
At the end of each phase, add to `private/INTERVIEW_GUIDE.md` under that phase's heading (the template is in `docs/PROJECT_PLAN.md`):
- what we built (1–2 bullets)
- key decisions and why (1 line each)
- what I did by hand and what you did. Be honest; don't overstate my part.
- one likely interview question with an answer marked **DRAFT**, which I'll rewrite in my own words

Keep it to bullets, short.
