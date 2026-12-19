# Interview Guide: NC Hospital Market Snapshot

## 60-second summary
**DRAFT** (rewrite in my own words, then say it out loud until it takes under a minute):
"I wanted to practice the kind of question a health system strategy team asks: who has the market, and where do we fit? So I built an end-to-end project on public CMS Medicare data for North Carolina hospitals. Python pulls the data, a DuckDB warehouse stores it, SQL cleans it and builds a star schema with seven automated quality checks, and Power BI turns it into a two-page report. The main findings: UNC Health handles 15.6% of the state's Medicare inpatient discharges, and 39.5% in the Triangle, more than Duke, but it has no hospital in the Charlotte metro. And 81% of its volume is at 4- or 5-star hospitals, compared with 51% for everyone else. CMS has no health-system field, so I built the UNC Health hospital list myself from its annual report. I worked with an AI coding agent: I made the business and design decisions and approved every step, and it wrote most of the code."

## The story this report tells
**In one sentence:** UNC Health's Medicare inpatient business is a regional story: strong in the Triangle, absent from Charlotte, and mostly at highly rated hospitals.

| Beat | What I say | Where to point |
|---|---|---|
| 1. The question | Who handles NC's Medicare inpatient care, and where does UNC Health fit? | Page 1 title |
| 2. The headline | UNC Health has 15.6% of 149,256 discharges | Cards |
| 3. The twist | That average hides geography: 39.5% of the Triangle, 11.9% of the rest of NC, and 0% of the Charlotte metro, which is about a fifth (20.5%) of the state's discharges | Region chart |
| 4. Is it about conditions? | Mostly not for common ones: 15–17% on all of the top 10. Some cardiac DRGs are much lower (4.6% and 8.4%) | Condition table, DRG slicer |
| 5. Is the volume at good hospitals? | 81% is at 4- or 5-star hospitals vs. 51% for everyone else. Rex and UNC Hospitals alone are almost half of UNC Health's volume, and both are 5-star | Page 2, star mix bar |
| 6. So what? | It tells a strategy team where to look next. It doesn't tell them what to do | Close |

**Why it's useful to a strategy team (the "so what")**
- **Triangle:** how do we protect a lead over Duke (39.5% vs. 35.7%)?
- **Charlotte:** is having no hospital there a deliberate choice or an opportunity?
- **Cardiac:** are the low shares a service gap, a referral pattern, or just where the big heart programs are?
- **Quality:** UNC Health also has a 1-star and a 2-star hospital. What could they learn from the 5-star ones?

**Don't overclaim:** this is one year of traditional Medicare, not the whole market. The data shows *what* the shares are, not *why*.

## Using AI responsibly: why this work can be trusted
**Short answer. DRAFT:** "AI wrote most of the code, and I'm open about that. What makes it trustworthy is how it was checked. Every total ties back to the CMS file, automated checks block bad data, and I can explain every number and decision. The AI made it faster. The question, the definitions and the judgment calls were mine."

| They might doubt... | My evidence | Show them |
|---|---|---|
| **Is it accurate?** | 149,256 discharges and $2.03 billion match the raw CMS file. Every Power BI measure was compared with the same number computed in SQL. | `sql/checks/04_totals_reconcile.sql` |
| **Is it validated?** | 7 SQL checks run every time, and if one fails nothing is exported. We fed in bad data on purpose to prove the checks catch it. | `sql/checks/` |
| **Is it valuable?** | It answers a real strategy question and ends with specific places to look next. | The story, above |
| **Is there human judgment in it?** | CMS has no health-system field, so I researched which hospitals are UNC Health from its audited annual report. I also chose how regions are drawn. | `seeds/` |
| **Can it be reproduced?** | Public data, one command rebuilds everything, and Git shows every change. | `run_pipeline.py`, commit history |
| **Is it honest?** | The limits are printed on the report, and this guide says who did what in each phase. | Report footnote |

**Mistakes that were caught (the strongest proof that someone was checking)**
- Two WakeMed hospitals shared a name, so a chart merged them into one bar. Fixed in SQL, and a new check stops it from happening again.
- Duke Health Raleigh is missing from CMS's hospital list. Dropping it would have made the Triangle numbers wrong.
- A draft chart title claimed more than the data showed, so it was reworded.

**On speed. DRAFT:** "Working with an agent, I had a working pipeline, data model and first report in about three days, then spent more time refining the report and learning the tool. My estimate is that building it the traditional way, with a data engineer and an analyst, would have taken weeks. The time I saved on typing code went into checking and understanding it."
- "Weeks" is my estimate, not something I measured, so say "I estimate".
- It's a portfolio project, not a production system: no scheduling, no user security, one year of data.

**Follow-ups to expect**
- *"So could anyone have done this with AI?"* **DRAFT:** "Anyone can get a chart out of AI. The hard part is knowing what to ask, noticing when a number is wrong, and deciding what counts as a UNC Health hospital. That part isn't automatic."
- *"What if the AI is wrong?"* **DRAFT:** "I assume it will be sometimes. That's why totals are tied back to the source and the checks run every time, instead of trusting the code because it runs."
- *"Can you explain this without the AI?"* Open `01_dim_hospital.sql` and walk through it one CTE at a time.

## Tell me about yourself (elevator speech)
**DRAFT.** This is about me, not the project; it ends by leading into the project. Rewrite anything that doesn't sound like me, and check every fact flagged below. About 2 minutes out loud. The short version is for when time is tight.

**Full version (about 2 minutes)**

I'm a finance-trained analyst who's always cared less about the numbers themselves and more about the decision they lead to.

I actually started college as a nursing major, because I wanted to work in healthcare. A few sponge baths at a nursing home taught me two things: I have enormous respect for nurses, and I'm not meant to be one. I graduated in finance instead, but I never really let go of healthcare.

My first real taste of analytics was an internship at Specialty Products & Insulation. I was handed about $4 million in contract labor spending across the U.S. and Canada, spread across three systems: the ERP, the general ledger and accounts payable. I reconciled them, built an accrual process so leaders could see the spending, and presented what I found to executives. They used it to support converting contract workers to full-time employees, which leadership estimated would cut labor costs by about 24%. That's when I realized the part I like most is the moment the numbers turn into a decision.

At Rack Room Shoes I did the same thing on the sales side, comparing Prime Day results year over year so the Marketplace team could plan promotions and budgets. Then I spent a school year in Spain teaching English to primary school kids, which taught me a lot about explaining things simply.

My brother, a developer at UNC Health, is the one who showed me that data could be my way back into healthcare, so I started my master's in data science and business analytics at UNC Charlotte. To test whether I'd like this kind of work, I built a project on public Medicare data for North Carolina hospitals: a SQL pipeline and a Power BI report on who handles the inpatient volume and how it lines up with quality ratings. It surfaced things like UNC Health holding almost 40% of the Triangle but having no hospital in the Charlotte metro, which is exactly the kind of question a strategy team asks.

So Strategy Analytics feels like the natural next step. I bring a finance foundation and a habit of turning messy data into recommendations leaders can act on, and I'm excited to apply that to healthcare while I keep growing my Power BI and Python skills.

**Short version (about 30 seconds)**

I'm a finance-trained analyst working on my master's in data science at UNC Charlotte. I started college in nursing, realized I wasn't meant to be a nurse, but kept wanting to work in healthcare. In my internships at SPI and Rack Room Shoes I turned messy spending and sales data into recommendations leaders acted on, including one that supported converting contractors to full-time employees. Recently I built a project on Medicare data for North Carolina hospitals, and that confirmed it: I want to do strategy analytics in healthcare, and UNC Health is where I'd most like to do it.

**Check before using**
- "I graduated in finance instead": did you switch majors at App State or change schools? Say it the way it happened.
- "spread across three systems": your resume says you cross-referenced them. If they actually disagreed and you found mismatches, say that; it's a stronger story.
- "taught me a lot about explaining things simply": keep it only if it's true for you; otherwise say what Spain did teach you.

**Delivery tips**
- The nursing line is the hook. Let it land, and smile.
- Slow down on the SPI result (24%) and the 40% Triangle finding; those are what people remember.
- End on the role, then stop. Let them pick what to ask next, usually the project, which you've practiced.

## Study sheet
### Numbers to know (2024 Medicare inpatient data)
| Fact | Number |
|---|---|
| NC Medicare inpatient discharges | 149,256 |
| Medicare payments | $2.03 billion |
| Hospitals with inpatient data / in the model | 78 / 122 |
| UNC Health share of discharges | 15.6% (23,256) |
| UNC Health hospitals (Medicare IDs) | 16, about 20 campuses |
| UNC Health share of the Triangle | 39.5% (Duke's three hospitals: 35.7%) |
| UNC Health hospitals in the Charlotte metro | 0 |
| 10 largest hospitals' share | about 48% |
| Discharges at 4–5 star hospitals | UNC Health 81%, everyone else 51% |
| Lower UNC Health shares | arrhythmia (DRG 310) 4.6%, coronary bypass (DRG 236) 8.4% |
| Average discharges per hospital | 5-star 3,237, 2-star 1,411 |
| Avg Medicare payment per stay | UNC Hospitals $24,040, Rex $11,806 (case mix) |
| Measures / SQL checks | 7 / 7 |

### Quiz yourself (answer out loud, then check the section named)
1. What does one row of the fact table mean? (*Phase 3: grain*)
2. Why store total payment instead of CMS's average payment? (*Weighted average*)
3. Why join on CCN and not hospital name? (*Phase 1 decisions*)
4. Why load everything as text first? (*Phase 2*)
5. What happens if a data quality check fails? (*Phase 3*)
6. What's the difference between a measure and a column? (*Measure, DAX and filter context*)
7. Why does Share of NC stay the same when you pick a region, but Share of Region changes? (*the measures table*)
8. Why Import mode and not DirectQuery? (*Import mode*)
9. Why is only UNC Health in color? (*Colors*)
10. Why a 100% stacked bar for the star-rating mix? (*Why each visual*)
11. What can't this data tell you? (*Limitations in the README*)
12. Which parts did you do, and which did the agent do? (*"Me vs. the agent" in each phase*)

### What I'd do next (if I had more time or worked at UNC Health)
- **All payers, not just Medicare:** add commercial, Medicaid and Medicare Advantage volume (for example from a state all-payer discharge dataset, which I'd need to look into) so the share becomes true market share.
- **Trends:** add earlier years to see whether UNC Health's share is growing in each region.
- **Competitors by system:** map Atrium, Novant, Duke and ECU Health hospitals, the same way I mapped UNC Health.
- **Fair cost comparisons:** compare payment for the same DRG across hospitals, or adjust for case mix.
- **Service areas by drive time,** not county lines, for a closer view of who competes with whom.

### Before the interview
- Open the `.pbip` in Power BI Desktop, select **Refresh**, and check that the totals read 149,256 and 15.6%.
- Clear every slicer, start on page 1, and collapse the Filters pane.
- Have the README and one SQL file (`sql/marts/01_dim_hospital.sql`) open in tabs.
- Practice the DRG slicer move (pick DRG 310) so it's smooth live.

## Architecture
Ingest → Store → Transform → Serve
- **Ingest:** Python pulls NC hospital info (CMS API) and Medicare inpatient volume by DRG (CMS CSV) into raw JSON.
- **Store:** Python loads both raw JSON files into a single-file DuckDB database (`raw` schema), every column kept as text.
- **Transform:** SQL files clean the raw text (`staging`), build a star schema (`marts`), run 7 data quality checks, then export the marts as Parquet files for Power BI. One command (`run_pipeline.py`) runs everything.
- **Serve:** Power BI Desktop imports the three Parquet files into a semantic model (3 tables, 2 relationships, 7 measures), saved as a Power BI Project (PBIP) so it lives in Git as text. Two report pages answer the question.

## How I worked
- Plan → approve → implement → review when needed → PR → merge
- First branch, commit and PR done by hand; agent-assisted after that
- Effort: Opus 5.5 at Medium by default, Low for small tasks, High for reviews (I matched effort to the task)
- Context: a new session per phase, with handoffs written to files so nothing gets lost

## Instructions, skills, MCPs
- CLAUDE.md: my rules for the agent
- powerbi-authoring skill + Power BI MCP: semantic model
- Power BI report CLI (from the same skill): wrote the first draft of the report pages as files, checked them, and took screenshots in Desktop to review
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
**Built**
- A Power BI semantic model on the three Parquet files: `Hospital` and `DRG` each filter `Inpatient DRG` (one-to-many, single direction), a `MartsFolder` parameter for the file path, friendly column names, hidden raw columns, and 7 measures. Every measure was checked against the same number computed in DuckDB SQL.
- Two report pages, **Market overview** and **Hospital comparison**, saved as a Power BI Project (PBIP) in `powerbi/`.
- Two SQL fixes found while building: Duke Health Raleigh's county (so it lands in the Triangle) and unique display names for the two WakeMed hospitals (Raleigh vs. Cary), plus a check that fails if two hospitals ever share a name.

**Decisions**
- Import mode: the data is small (4,459 fact rows) and changes once a year, so a copy inside Power BI is fastest and simplest.
- Measures instead of summing columns in visuals: one definition of "discharges" or "share" that every visual reuses.
- Average payment = total payment ÷ total discharges (a weighted average), never an average of CMS's averages.
- Fluent 2 base theme (Power BI's default) with no custom theme; my own page background; one highlight color for UNC Health.
- PBIP instead of PBIX: the model and pages are text files, so Git shows exactly what changed.

**Me vs. the agent**
- Me: chose the question and the story for both pages, approved the plan and every design choice, accepted the Power BI MCP license terms, decided on the WakeMed fix and the extra measure, picked the page background template, practiced rebuilding the visuals by hand in Power BI Desktop, and finished both pages (formatting, colors, slicers, layout). The final Hospital comparison page is Claude's first version with my edits, not a from-scratch rebuild.
- Agent: built the model through the Power BI MCP (relationships, measures, formats), checked every measure against DuckDB, wrote the SQL fixes, checked the Microsoft docs, and built the first version of both pages as PBIR files, then checked them with screenshots in Desktop and fixed what looked wrong (cut-off columns, rounded numbers, colors, an overstated title).

**Likely question:** "Walk me through your dashboard."
**DRAFT:** See the screen-share walkthrough below. Start with the question, then the four headline numbers, then one finding per visual, and end with the caveats in the footnote.

### Phase 5: Wrap-up
**Built**
- Final report pages, a PDF of the report, README screenshots, this study guide, and an aligned resume and cover letter.

**Decisions**
- One fact sheet for every number, so the README, report, resume and cover letter can't disagree.
- Say "149K discharges at 78 hospitals", not 122: 122 is the full hospital list, and only 78 have inpatient data.
- Share a PDF and screenshots instead of a live link, so anyone can open the report without a Power BI account.

**Me vs. the agent**
- Me: defined what "finished" means, finished the report pages, exported the report PDF, reviewed the resume and cover letter.
- Agent: drafted the README, this guide and the project wording in the resume and cover letter, checked every number against the fact sheet, and exported the resume and cover letter PDFs.

**Likely question:** "How do you know your numbers are right?"
**DRAFT:** I checked them at each step. SQL checks stop the pipeline if totals don't match the raw CMS file, if keys repeat, or if a row has no matching hospital. Every Power BI measure was compared with the same number computed in SQL. Then one fact sheet was used to check the README, report, resume and cover letter.

## Report design choices

### The question the report answers
"Which North Carolina hospitals handle the most Medicare inpatient volume, for which conditions, and how do they compare on CMS quality ratings? Where do UNC Health hospitals fit?"
- Why a strategy team cares: market share by region and by condition shows where a system is strong, where competitors lead, and where there's room to grow. Pairing volume with quality shows whether the volume sits at well-rated hospitals.
- Page 1 answers "who has the volume, and where does UNC Health fit?" Page 2 answers "does volume line up with quality, and how do UNC Health hospitals compare?"

### Quick answers: "Why did you design it that way?"
| Question | Answer |
|---|---|
| Why is the title at the top left? | People here read left to right, top to bottom, so that's where eyes land first. The title is the question, so it gets that spot. |
| Why are the big numbers next? | Headline first, detail later. The page goes from title, to four numbers, to charts, to a detailed table. |
| Why are the slicers at the top right? | Easy to find, but they don't compete with the title. They're in about the same place on both pages, so you only learn it once. |
| Why slicers and not the Filters pane? | Viewers can see slicers on the page, including what's selected. The Filters pane is tucked away. |
| Why use a template? | A clean, finished look without spending time drawing backgrounds, so my time went into the data and the story. |
| Why blue and gray? | Blue means UNC Health. Gray means "for comparison". Your eye goes to blue first. |
| Why only two pages? | Two questions, two pages: who has the volume, and how does it line up with quality. |
| Why no pie charts or map? | Bar lengths are easier to compare than pie slices. With only three regions, a bar chart answers the question faster than a map. |

Microsoft's own report tips back up the layout: put the most important information at the top, show more detail as people read on, and make key numbers the biggest. ([Report design tips](https://learn.microsoft.com/power-bi/create-reports/desktop-tips-and-tricks-for-creating-reports))

### Screen-share walkthrough (about 3 minutes, Power BI Desktop open)
1. **The question** (page 1 title): "I wanted to know who handles NC's Medicare inpatient volume and where UNC Health fits."
2. **Headline numbers:** 149,256 Medicare discharges, $2.03 billion in Medicare payments, 78 hospitals with data, UNC Health at **15.6%**.
3. **Top 15 bar chart:** "Volume is concentrated: the 10 largest hospitals handle about 48% of discharges. Rex and UNC Hospitals are UNC Health's two biggest."
4. **Region chart:** "UNC Health holds **39.5%** of the Triangle, more than Duke's three hospitals combined (35.7%), but has no hospital in the Charlotte metro. Charlotte is Atrium and Novant territory."
5. **Condition table, then the DRG slicer live:** "The top conditions are sepsis, heart failure and pneumonia, and UNC Health's share is steady at 15–17% on these. If I pick a cardiac DRG in the slicer, the share drops: arrhythmia (DRG 310) is 4.6% and bypass surgery (DRG 236) is 8.4%. That's a possible gap a strategy team would ask about."
6. **Page 2, star mix bar:** "**81%** of UNC Health's Medicare discharges are at 4- or 5-star hospitals, compared with 51% for everyone else. 56% are at 5-star hospitals."
7. **Scatter:** "5-star hospitals average about 3,200 discharges each vs. about 1,400 for 2-star, but the relationship is loose: some of the largest hospitals are 3-star. I wrote the title to say exactly that, not more."
8. **Table:** "Every hospital side by side. UNC Hospitals averages about $24,000 per stay vs. Rex at about $11,800. That's case mix, not efficiency: an academic medical center treats sicker patients."
9. **Footnote and caveats:** 2024 data with today's star ratings and membership; CMS hides counts under 11; critical access hospitals aren't in this dataset.

### Why each visual (purpose → why this chart type)
| Visual | Purpose | Why this type |
|---|---|---|
| Multi-value card (4 numbers) | Size of the market and UNC Health's overall share, before any detail | One card with four values keeps them aligned and evenly spaced; cards are for a few headline numbers |
| Top 15 hospitals (horizontal bar) | Who has the volume; where UNC Health ranks | Horizontal bars fit long hospital names; sorted largest first; data labels instead of an axis so the exact number is on the bar. Top 15 (a Top N filter) because 78 bars would be unreadable. |
| UNC Health share by region (bar) | Where UNC Health is strong (Triangle) and absent (Charlotte) | Only 2–3 regions, so a simple bar with labels is easiest to read. The subtitle explains the missing Charlotte bar, because a blank is easy to misread. |
| Top 10 conditions (table with shading) | Which conditions drive volume and UNC Health's share of each | Condition names are long sentences, which fit a table better than a chart axis. The light-to-dark blue shading lets the eye find the highest shares without reading every number. |
| Scatter (star rating vs. discharges) | Do higher-rated hospitals handle more volume? | Scatter is the standard chart for "is X related to Y?" One dot per hospital, UNC Health in blue. |
| 100% stacked bar (star mix by group) | Is UNC Health's volume at better-rated hospitals than everyone else's? | Comparing UNC Health (23K discharges) with everyone else (126K) in raw numbers would be unfair; 100% bars compare the *mix*, so the groups are on equal footing. |
| Hospital table | The detail behind every chart, for "what about hospital X?" questions | A table is the right answer when people want to look up exact values. Sorted by discharges. |
| Footnote | Honesty about the data's limits | Caveats belong on the page, not only in my head. |

### Titles
- Page titles are the question the page answers, so the viewer knows what to look for.
- Visual titles say what the chart shows; subtitles say how to read it or give a caveat ("No UNC Health hospital is in the Charlotte metro, so that region has no bar").
- Where a title states a finding, it is only as strong as the data: the scatter says "5-star hospitals average more Medicare stays, but volume varies widely at every rating", not "higher quality means more volume".

### Slicers vs. filters
- **The difference:** a slicer is a control *on the page* that the viewer uses. A filter lives in the *Filters pane* and is mostly set by me, the report author. In SQL terms both add a `WHERE`; the difference is who controls it.
- **What I made slicers:** Region, Hospital type and Condition (DRG), because those are the questions a viewer will want to ask.
- **What I made filters:** Top 15 hospitals and Top 10 conditions. Those are design choices that keep the charts readable, so they sit on the visual itself. ([Microsoft Learn: Slicers vs. Filters pane](https://learn.microsoft.com/power-bi/visuals/power-bi-visualization-slicers#slicers-vs-filters-pane))
- Both work together: pick Triangle in the slicer and the Top 15 becomes the top 15 *in the Triangle*.
- Placement: the three slicers sit at the top right of both pages. The viewer always knows where the filters are, and the title keeps the top-left spot, where people look first.
- Dropdowns instead of lists: they take little space and work for long lists (354 DRGs). The DRG dropdown has a search box.
- Each page's slicers filter only that page (not synced yet), so I can show page 1 for all of NC and page 2 for one region.

### Colors
- **One highlight color:** UNC Health in blue, every other hospital in gray. The viewer's eye goes straight to UNC Health, which is the point of the report. Blue also nods to UNC's Carolina blue.
- **Blue means UNC Health, and only that.** The star-rating bar uses shades of green instead, light to dark for 1 to 5 stars, because star ratings are ordered and a single-hue scale shows order. Unrated hospitals are light gray.
- The condition table's shading runs from white to light blue (higher UNC Health share = darker).
- **Accessibility, honestly:** I avoided red/green, and the blue is clearly darker than the gray, so the groups still differ in brightness and not only in color. But it isn't perfect: Microsoft lists blue with gray among the pairs some color-blind viewers struggle with, and the white labels on the gray bars are low contrast. Next version: dark labels on the gray bars. ([Accessibility](https://learn.microsoft.com/power-bi/create-reports/desktop-accessibility-creating-reports#themes-contrast-and-colorblind-friendly-colors))

### Theme and template
- **Theme:** Fluent 2, Power BI's default base theme for new reports. It gives a 1920×1080 canvas, a gray background, rounded corners, consistent fonts and subtitles on every visual. I kept the default rather than a custom theme so all formatting is consistent and easy to explain. ([Microsoft Learn: Visual defaults, Fluent 2](https://learn.microsoft.com/power-bi/create-reports/power-bi-reports-visual-defaults#fluent-2))
- **Template:** a page background image ("Crystal Mint") that I added to both pages: a soft gradient from white in the middle to light blue and mint at the edges. It scales to the page (**Fit** on page 1, **Fill** on page 2) and exports to PDF without distortion. Calm blue/mint suits healthcare and doesn't compete with the UNC Health blue in the charts. **Source:** Bas from How to Power BI. I didn't design the background myself; the layout, visuals and colors on top of it are this project's.
- **Why use a template at all?** It gives the report a polished, consistent look fast, and it's normal practice: many companies have a standard report template. It changes how the report looks, not what it says.
- A theme and a template are different: the theme controls how every visual looks (fonts, colors, padding); the background is just a picture behind the visuals.

### Sharing the report
- **Power BI Desktop is free** and needs no account. That's how I demo it live.
- **Power BI service (the website)** needs a work or school account; Gmail isn't accepted. With a free license I can publish to *My workspace* for myself, but **sharing a link needs a Pro or Premium Per User license** for me and the viewer. ([Licenses](https://learn.microsoft.com/power-bi/fundamentals/end-user-license#licenses), [personal email](https://learn.microsoft.com/power-bi/fundamentals/service-self-service-sign-up-help#sign-up-and-account-access))
- **Publish to web** makes a public link anyone can open with no sign-in. It's off unless the organization's admin turns it on, and free users can't create one. The data here is public CMS data, so it would be safe content-wise. ([Publish to web](https://learn.microsoft.com/power-bi/collaborate-share/service-publish-to-web))
- **What I do instead:** PDF export (**File → Export → Export to PDF**, one page per report page; saved as `docs/NC_Hospital_Market_Snapshot.pdf`, and the background image did export), screenshots in the README, the GitHub repo (anyone with Power BI Desktop can open the PBIP and rebuild the data with `run_pipeline.py`), and a live demo in Desktop. ([Export to PDF](https://learn.microsoft.com/power-bi/collaborate-share/end-user-pdf#export-to-pdf-from-power-bi-desktop))

### Defending the decisions (likely questions)
**"Why did you put the data in a semantic model instead of just querying SQL?"**
**DRAFT:** The SQL warehouse does the cleaning and builds the tables. The semantic model is the layer people actually use: it knows how the tables relate and holds the business definitions, like "UNC Health share", in one place. Every visual and every slicer reuses the same measure, so a number on page 1 and page 2 can't disagree.

**"Why DuckDB and Parquet? We use SQL Server / Fabric / Snowflake."**
**DRAFT:** For a one-person project I wanted a real SQL warehouse with no server to set up, and DuckDB is a full SQL database in one file. The SQL I wrote is standard: CTEs, joins, window functions, so it would move to SQL Server or Fabric with small changes. Parquet is just the hand-off format: a compressed table file that keeps column types, which Power BI imports directly. In Fabric, the same layers would be a lakehouse and Direct Lake instead of Import.

**"How do you know the numbers are right?"**
**DRAFT:** Three layers of checking. The pipeline runs 7 SQL data quality checks and refuses to export if one fails, including one that confirms the fact table's total matches what CMS sent: 149,256 discharges. Then I checked each Power BI measure against the same number computed in SQL, including edge cases like a single hospital and a single DRG. And the report's footnote is upfront about what the data can't show.

**"Why is the average payment so different between UNC Hospitals and Rex?"**
**DRAFT:** Case mix. UNC Hospitals is the academic medical center, so it gets the most complex cases: transplants, trauma, bypass surgery. Rex has more routine admissions. Medicare pays more for complex DRGs, so a higher average per stay doesn't mean less efficient. To compare efficiency fairly you'd compare the same DRG across hospitals, which the DRG slicer lets you do.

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

**Granularity of every dataset (what one row means)**

Think of grain as "what's one line on the receipt?" If you don't know it, you'll end up adding things twice.

| Dataset | One row = | Rows | Key (unique) | Where it comes from |
|---|---|---|---|---|
| CMS Hospital General Information (raw → `stg_hospital`) | one NC hospital in CMS's hospital list | 121 | CCN | CMS Provider Data Catalog |
| CMS Medicare Inpatient by Provider and Service (raw → `stg_inpatient_drg`) | one hospital × one DRG, for 2024 | 4,459 | CCN + DRG code | data.cms.gov |
| UNC Health seed (`seeds/unc_health_hospitals.csv`) | one UNC Health hospital | 16 | CCN | built by hand |
| County → region seed (`seeds/county_region.csv`) | one county that belongs to a named region | 14 (8 Charlotte metro, 6 Triangle) | county | built by hand; any county not listed = "Rest of NC" |
| **`dim_hospital`** (Power BI: **Hospital**) | one NC hospital | 122 | CCN | CMS list (121) + Duke Health Raleigh, which is only in the inpatient file |
| **`dim_drg`** (Power BI: **DRG**) | one DRG (condition / procedure group) | 354 | DRG code | every DRG that shows up in NC's 2024 data, not all ~750 MS-DRGs |
| **`fact_inpatient_drg`** (Power BI: **Inpatient DRG**) | one hospital × one DRG, for 2024 | 4,459 | CCN + DRG code | the inpatient file, cleaned |

What's **not** in the data (people ask):
- **No patient rows.** CMS only publishes totals per hospital × DRG. You can't see a single stay, a patient's age, or a date.
- **No months or years.** One year (2024), so no trends and no date table.
- **Pairs with fewer than 11 stays are missing**, because CMS hides small counts for privacy. So the totals undercount a little.
- **Averages come pre-made.** CMS gives `avg_medicare_payment` per row. That's why our Avg Medicare Payment measure is total ÷ total, not an average of averages.

How the grains fit together:
- The fact table is the most detailed. Both dimensions are one row per thing, so each fact row matches exactly one hospital and one DRG. That's why the relationships are one-to-many and filters flow from dimension → fact.
- The seeds get folded into `dim_hospital` (UNC Health flag, region), so they don't show up as separate tables in Power BI.
- How I'd say it: "The fact table is hospital by DRG for 2024, one row per pair, about 4,500 rows. The hospital dimension is one row per hospital and the DRG dimension is one row per DRG. There's no patient-level or monthly data, CMS only publishes the totals."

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

**DuckDB**
- What: a SQL database that lives in one file (`data/warehouse.duckdb`). No server, no login, no install beyond a Python package. You write normal SQL against it.
- Excel version: like an Excel workbook you query with SQL instead of formulas, and that handles millions of rows.
- SQL Server version: the same idea as a SQL Server database with schemas (`raw`, `staging`, `marts`), minus the server. It's built for analysis (fast `GROUP BY` and `SUM` over many rows), not for an app taking many small writes.
- Why here: one person, small data, and I wanted real SQL layers I can explain. In a hospital system this would be SQL Server, Snowflake or a Fabric lakehouse; the SQL would mostly carry over.
- How I'd say it: "DuckDB gave me a real SQL warehouse in a single file, so the project runs on a laptop with one command."

**Semantic model**
- What: the layer inside Power BI between the tables and the visuals. It holds the tables, how they relate, and the business calculations (measures), with friendly names and formats.
- Excel version: a PivotTable's data model: you load tables, link them, and define calculated fields once, then any PivotTable can use them.
- SQL version: think of it as a set of saved views plus the join logic, so report users never write a join; they drag a field and the model knows how to get there.
- Ours: 3 tables (`Hospital`, `DRG`, `Inpatient DRG`), 2 relationships, 7 measures. Columns people shouldn't sum by mistake (raw discharges, payments) are hidden, so everyone uses the measures.
- How I'd say it: "The semantic model is where the business definitions live, so every visual answers with the same definition of share."

**Relationship (one-to-many, single direction)**
- One hospital row matches many fact rows (one per DRG). Picking a hospital filters the fact table, but filtering the fact table doesn't filter the hospital list back.
- SQL version: the `JOIN fact ON fact.ccn = hospital.ccn` that Power BI writes for you, with `Hospital` as the lookup side.
- Why single direction: it's the predictable default for a star schema; filters flow from labels (dimensions) to numbers (facts).

**Measure, DAX and filter context**
- A measure is a formula that's recalculated for every cell of a visual, using whatever filters apply there: the slicers, the bar's hospital, the table row's DRG. Those filters are the *filter context*.
- SQL version: a measure is a `SUM(...)` whose `WHERE` and `GROUP BY` come from the visual. A bar for Rex Hospital is `SUM(discharges) WHERE hospital = 'Rex'`, plus whatever the slicers add.
- DAX is the formula language for measures, like Excel formulas built for tables.
- `CALCULATE` changes the filters for one calculation. `REMOVEFILTERS(Hospital)` means "ignore which hospital, region or type is selected". It's how you get a denominator.

| Measure | What it means | SQL / Excel equivalent |
|---|---|---|
| Total Discharges | Sum of discharges in the current filters | `SUM(discharges)` |
| Total Medicare Payment | Sum of Medicare payments | `SUM(medicare_payment)` |
| Avg Medicare Payment | Payment per stay, weighted by volume | `SUM(payment) / SUM(discharges)`, never `AVG(avg_payment)` |
| Hospital Count | Hospitals with inpatient data in the current filters | `COUNT(DISTINCT ccn)` from the fact table (78, not 122: critical access and psych hospitals have no rows) |
| Share of NC Discharges | This hospital's share of all NC volume | `SUM(x) / SUM(x) OVER ()`, a grand total that ignores the hospital filters |
| Share of Region Discharges | This hospital's share of its own region | `SUM(x) / SUM(x) OVER (PARTITION BY region)` |
| UNC Health Share | UNC Health's share of whatever is selected | `SUM(CASE WHEN is_unc THEN x END) / SUM(x)`, like `SUMIFS / SUM` in Excel |

**Why 78 hospitals and not 122?**
- Two different lists. The **Hospital** table is basically the phone book: all 121 NC hospitals in CMS's hospital list, plus Duke Health Raleigh, which bills Medicare but somehow isn't in that list. That's 122.
- The **Inpatient DRG** table only has hospitals that actually billed Medicare for inpatient stays in this file. That's 78.
- So who's missing? Mostly hospitals Medicare pays a different way, or doesn't pay at all:

| Hospital type | In the list | Have inpatient data | What's going on |
|---|---|---|---|
| Acute care | 80 | 77 | 3 have no rows, probably because every DRG they had was under 11 stays, and CMS hides those |
| Critical access | 20 | 0 | Small rural hospitals; Medicare pays them differently, so they're not in this file |
| Psychiatric | 15 | 0 | Different Medicare payment system |
| VA | 4 | 0 | Paid by the VA, not Medicare |
| Military (DoD) | 2 | 0 | Not Medicare either |
| Duke Health Raleigh | 1 | 1 | In the inpatient file, just not in the hospital list |

- **Hospital Count = 78** really means "hospitals that billed Medicare for inpatient stays in whatever's filtered."
- The other 44 still sit in the Hospital table, they just have blank numbers. Power BI hides rows where every measure is blank, so they never show up in the charts.
- How I'd say it: "This file only covers hospitals paid under Medicare's main inpatient system. Critical access, psych, VA and military hospitals get paid differently, so 78 of North Carolina's 122 hospitals show up."

**Import mode**
- Power BI copies the data from the Parquet files into its own compressed in-memory store when you hit Refresh. Visuals then query that copy, which is very fast.
- Excel version: like pasting values from another workbook instead of keeping live links; you refresh to pull the latest.
- Why: small data that changes once a year. DirectQuery (live queries to the source) is for data too big to copy or that must be up to the minute.

**Power Query parameter (`MartsFolder`)**
- A named setting that holds the folder path to the Parquet files. All three table queries use it.
- Excel version: one input cell that every formula points to, so you change the path in one place.
- Why: if the repo moves to another computer, you change one value instead of editing three queries.

**Top N filter**
- A filter on one visual that keeps only the top N items by a value: here, the top 15 hospitals by discharges and the top 10 DRGs.
- SQL version: `ORDER BY SUM(discharges) DESC` with `TOP 15`. It respects the slicers, so with Region = Triangle you get the Triangle's top 15.

**Conditional formatting**
- Cell colors driven by the value, like Excel's color scales. The condition table shades UNC Health share from white (low) to blue (high).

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
| **Semantic model** | The hospital's master chargemaster: one agreed definition of every item, so every department bills it the same way. |
| **Measure** | A formula on a whiteboard that recalculates for whichever unit you point at. |
| **DAX** | The formula language for measures, like Excel formulas built for whole tables. |
| **Filter context** | The filters applied to one cell of a visual, like a census report run for "this unit, this month". |
| **Relationship (one-to-many)** | One patient, many visits: the patient table looks up into the visit table by ID. |
| **Import mode** | Photocopying the chart into Power BI so it reads fast; refresh to get a new copy. |
| **Power Query parameter** | One input cell every formula points to, like the date at the top of a schedule. |
| **Top N filter** | Showing only the 15 busiest units on the board. |
| **Conditional formatting** | Color-coding a lab result sheet so high values jump out. |
| **Base theme (Fluent 2)** | The hospital's standard form template: fonts, spacing and colors every form starts from. |
| **Page background (template)** | Letterhead paper: it sits behind the content and doesn't change it. |
| **Highlight color** | The one red wristband in a ward: one color draws the eye to what matters. |
| **Publish to web** | Posting a flyer on a public bulletin board: anyone can read it, no badge needed. |
| **Power BI Pro license** | A badge that lets you share reports with colleagues; both people need one. |

## Likely questions
**"Walk me through a SQL transform."**
**DRAFT:** I'd open `01_dim_hospital.sql`. It builds the hospital table in steps, one CTE each: start from the cleaned CMS hospital list, add the one hospital that's only in the inpatient data (Duke Health Raleigh), fix its county with a documented override, join my UNC Health seed to flag members, join the county-to-region seed, and add the city when two hospitals share a name, like the two WakeMeds. Each CTE does one job, so you can read it top to bottom, and a check afterwards makes sure every key is unique.

**"What did the agent do, and what did you do?"**
**DRAFT:** I set the rules and made the decisions; the agent did most of the typing. I chose the question, wrote the rules file it follows, approved a written plan before each phase, made the definition calls (which hospitals count as UNC Health, how regions are drawn), researched UNC Health's hospitals myself and built those seed files, chose the report's story and design, and merged every pull request. The agent wrote most of the Python and SQL and the first version of the report pages. I practiced rebuilding the visuals by hand, then reworked the pages into the final version. I can explain every file, and the interview guide records who did what in each phase.

**"What went wrong, and how did you fix it?"**
**DRAFT:** Two examples. The CMS inpatient API went down mid-project, so I switched to the CSV that CMS publishes and checked the row counts matched exactly. And while designing the report, the two WakeMed hospitals showed up as one bar because both were named "Wakemed". I fixed the names in SQL and added a check that fails if any two hospitals share a name, so it can't happen again silently.

**"How would you handle data with patient information?"**
**DRAFT:** This project uses only public, aggregated CMS data, and CMS already hides any count under 11. With real patient data I'd follow HIPAA and the health system's rules: work only inside approved, secured systems, use the minimum data needed, never copy it to a laptop or a personal tool like this repo, and use de-identified or aggregated data for reporting. And I wouldn't send patient data to an AI tool unless the organization had approved that tool for it.

## Demo outline (5 minutes)
1. The question and why it matters to a health system (30 sec)
2. Architecture diagram (1 min)
3. One SQL file, explained (1 min)
4. The report, live: follow the screen-share walkthrough under Report design choices (2–3 min)
5. What I learned and how I worked with the agent (30 sec)
