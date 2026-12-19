# NC Hospital Market Snapshot: Project Plan

**Goal:** In 1–2 days, build an end-to-end pipeline that ends in a Power BI report on North Carolina hospitals, using an AI agent as a teammate. Then be able to walk an interviewer through how it works and how I built it.

**Deliverables:** a public GitHub repo · a Power BI report (`.pbip`) · `private/INTERVIEW_GUIDE.md` · a 5-minute demo

---

## Architecture

```
 CMS APIs ──► INGEST ──► STORE ──► TRANSFORM ──► SERVE
 (public)    Python     DuckDB     SQL files     Power BI
             requests   raw.*      staging.*     Import mode
             data/raw/             marts.*  ──►  .pbip report
                                   checks        (Parquet files)
```

**How the tools fit together**
- **CLAUDE.md** = instructions: who I am, how we work, the rules.
- **Skills** = know-how: `powerbi-authoring` teaches the agent good Power BI modeling.
- **MCP servers** = access: Microsoft Learn (official docs) and the Power BI MCP (talks to Power BI Desktop).

---

## Setup (Day 1 morning, about 1 hour)

**Install:** Git · VS Code · Python 3.12+ · Node.js 18+ (LTS) · Power BI Desktop ✅ · Claude desktop ✅ · a GitHub account

1. **Create the repo.** On GitHub, go to **New repository** → name it `nc-hospital-snapshot`, make it **Public**, add a README, and set the .gitignore to **Python**.
2. **Clone it.** In VS Code, choose **Clone Git Repository**, paste the repo URL, and pick a folder such as `C:\Users\David\Projects\`. Open the folder. Copy `CLAUDE.md` into the repo's root folder, and this plan into a new `docs/` folder. Don't commit yet; that happens in Phase 0.
   - **Private context:** first add a line `private/` to `.gitignore` and save it. Then create a `private/` folder and put the resume, cover letter and job posting in it. Claude can read them, but Git ignores them, so they never reach the public repo. Check: in VS Code's Source Control panel, nothing from `private/` should appear.
3. **Point Claude at it.** In the Claude desktop app, open **Code** → **This computer** → select the repo folder. Skip "Add instructions," because we bring our own CLAUDE.md. Set the model to **Opus 5.5 · Medium**.
4. **Install the plugins.** Use the **Plugins** page in the app, or run these commands in a session:
   ```
   /plugin marketplace add microsoftdocs/mcp
   /plugin install microsoft-docs@microsoft-docs-marketplace
   /plugin marketplace add microsoft/skills-for-fabric
   /plugin install powerbi-authoring@fabric-collection
   ```
   Start a new session, then ask: *"What skills and MCP servers do you have?"* This is only a check that the install worked.
5. **Kick off Phase 0** with the first prompt below.

### Kickoff prompts (copy and paste)

**First session (Phase 0):**
> Hi, I'm David. Read CLAUDE.md and docs/PROJECT_PLAN.md, then give me a 5-line summary of the project and how we'll work, so I know you've got it. Then start Phase 0: walk me through creating a branch, committing these two files, pushing, opening a PR on GitHub, and merging it. I'll do every step myself. Explain each one in 2–3 sentences with an analogy, then wait for me to say "done" before the next one.

**Start of each phase (new session):**
> Read docs/PROJECT_PLAN.md. We're starting Phase N: <name>. Write the plan in docs/plans/phase-N-<name>.md. No code until I approve it.

**Picking up after a handoff:**
> Read docs/PROJECT_PLAN.md and docs/plans/phase-N-<name>.md, then continue from Status.

**Day-to-day:** talk to Claude in the desktop app. Watch the files change, and use the **Source Control** panel in VS Code to see diffs, branches and commits. Avoid editing the same file in both apps at the same time.

---

## Working loop

```
plan ──► I approve ──► implement on a branch ──► (review, only if needed) ──► PR ──► I merge
```

**Which effort level to use (one model, Opus 5.5; switch the effort in the app):**
| Use | Effort |
|---|---|
| Small or mechanical tasks: README, renames, formatting | Low |
| Default: planning and building | Medium |
| Reviews, or when we're stuck on a bug | High |

*Why one model:* in published comparisons, Opus at Low scores about the same as Sonnet at Medium, for about the same cost, because Opus needs fewer tokens. Matching the effort level to the task is simpler than switching models.

**Sessions and context:** each chat session has a memory limit (its context). As a session gets long, Claude starts forgetting details or repeating mistakes. Long sessions also get summarized automatically, and the summary loses detail. Our files (CLAUDE.md, the plans, Git history) are the real memory, so starting fresh is cheap.

*When to start a new session:*
- at the start of every phase (the default)
- when Claude forgets an earlier decision or repeats a mistake
- before a side trip, such as a tricky bug or a question unrelated to the phase

*How:*
1. Commit any work in progress.
2. Type **"handoff"**. Claude updates the plan's `## Status` section and commits it.
3. In the desktop app, click **New**, keep the same folder, and set the model.
4. First message: *"Read docs/PROJECT_PLAN.md and docs/plans/phase-N-….md, then continue from Status."* (Claude reads CLAUDE.md automatically.)

---

## Phases

| # | Phase | What happens | I do by hand | Done when |
|---|---|---|---|---|
| 0 | **Setup + first PR** | Add `CLAUDE.md` and this plan on a branch | Everything: branch, commit, push, PR, merge | PR merged on GitHub |
| 1 | **Ingest** | Python calls both CMS APIs, filtered to NC, handles paging, and saves raw JSON | Approve the plan, run the script | Raw files exist, row counts printed |
| 2 | **Store** | Load raw files into DuckDB `raw` tables | Run my first `SELECT COUNT(*)` against the database | Counts match Phase 1 |
| 3 | **Transform** | SQL staging → marts (`dim_hospital`, `fact_inpatient_drg`), checks, Parquet export, one `run_pipeline.py` | Build `seeds/unc_health_hospitals.csv`; read every SQL file | Checks pass, Parquet files written |
| 4 | **Serve** | Load Parquet into Power BI (Import), build the star schema and measures with the skill + MCP, save as `.pbip` | **Design the report pages and visuals** | The report answers the question |
| 5 | **Wrap-up** | README (architecture + screenshot), final review, finish the interview guide | Rewrite every DRAFT answer in my own words, rehearse | I can demo it in 5 minutes |

**Starting measures:** Total Discharges · Avg Medicare Payment (weighted by discharges) · Share of NC Discharges · UNC Health Share

**Report idea (I decide the final design):**
- **Page 1, Market overview:** KPI cards, top hospitals by discharges, slicers for health system, hospital type and DRG
- **Page 2, Hospital compare:** volume vs. star rating, with UNC Health hospitals highlighted
- **Optional, if time allows: Charlotte vs. Triangle.** Add a `region` column (Charlotte metro / Triangle / Rest of NC) from a small county-to-region seed CSV built in Phase 3, then add a region slicer. This gives the report a talking point: who leads in each market, and where UNC Health is strongest.

---

## Schedule

| Day 1 | Day 2 |
|---|---|
| Setup + Phase 0 (manual PR) | Phase 4: Power BI model (agent) + my page design |
| Phase 1: Ingest | Phase 5: README, review, interview guide |
| Phase 2: Store | Rehearse the demo twice |
| Phase 3: Transform | Update the resume project bullet with real numbers |

---

## Glossary in plain English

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

---

## Interview guide template (`private/INTERVIEW_GUIDE.md`)

```markdown
# Interview Guide: NC Hospital Market Snapshot

## 60-second summary
What I built, why, and what it shows.

## Architecture
Ingest → Store → Transform → Serve (diagram + one line per step)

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
### Phase 2: Store
### Phase 3: Transform
### Phase 4: Serve
(built · decisions · me vs. agent · likely question + answer)

## Report design choices
Template/theme, filter placement, why each visual

## If I built this in Fabric
Lakehouse instead of DuckDB, notebooks or pipelines for ingest, Direct Lake instead of Import

## What I learned
Git (local vs. remote, branches, PRs), source control, VS Code, working with an agent

## Glossary
One-line analogies for each concept (starts from the PROJECT_PLAN glossary; add to it as we go)

## Likely questions
- Walk me through a SQL transform.
- What did the agent do vs. what did you do?
- What went wrong, and how did you fix it?
- How would you handle data with patient information?
```

## Demo outline (5 minutes)
1. The question and why it matters to a health system (30 sec)
2. Architecture diagram (1 min)
3. One SQL file, explained (1 min)
4. The report, live: layout, filters, why these visuals (2 min)
5. What I learned and how I worked with the agent (30 sec)
