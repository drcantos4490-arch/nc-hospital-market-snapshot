# Interview Guide: NC Hospital Market Snapshot

## 60-second summary
_To write in Phase 5: what I built, why, and what it shows._

## Architecture
Ingest → Store → Transform → Serve
- **Ingest:** Python pulls NC hospital info (CMS API) and Medicare inpatient volume by DRG (CMS CSV) into raw JSON.
- **Store:** _Phase 2_
- **Transform:** _Phase 3_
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
### Phase 3: Transform
### Phase 4: Serve

## Report design choices
_Phase 4: template/theme, filter placement, why each visual._

## If I built this in Fabric
Lakehouse instead of DuckDB, notebooks or pipelines for ingest, Direct Lake instead of Import

## What I learned
Git (local vs. remote, branches, PRs), source control, VS Code, working with an agent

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
