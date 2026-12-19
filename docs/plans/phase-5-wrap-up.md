# Phase 5: Wrap-up

## Goal
Finish the project so it can go into an application and an interview. "Done" means seven things, as David defined them:
1. A polished GitHub README
2. A polished PDF resume
3. A polished PDF cover letter
4. A polished PDF of the Power BI report
5. All of the above agree with each other
6. A thorough interview guide to study from and explain the project
7. An elevator speech for "Tell me about yourself", in the interview guide (modeled on one a friend wrote that David likes)

## Where each item stands (2026-12-19)
| # | Item | Status | What's missing |
|---|---|---|---|
| 1 | README | Done, with screenshots of the final pages | Nothing |
| 2 | Resume | Done: one-page PDF in `private/` | Nothing |
| 3 | Cover letter | Done: one-page PDF in `private/`, dated December 19, 2026; "owned by the state" matches UNC Health's own program text | Update the date if sent later |
| 4 | Report PDF | Done: `docs/NC_Hospital_Market_Snapshot.pdf`, linked from the README | Nothing |
| 5 | Alignment | Done: README, report PDF, resume and cover letter match the fact sheet | Nothing |
| 6 | Interview guide | Phases 1–5, 60-second summary, study sheet, dataset grain, the story, using AI responsibly, and design answers written | David rewrites the DRAFT answers on his own |
| 7 | Elevator speech | Done: David approved it (2026-12-19) | Nothing |

**From the job posting:** the application wants **one combined PDF** with the cover letter (addressed to the "AIP Selection Committee"), resume and unofficial transcript, uploaded in the resume field. So items 2 and 3 end as separate PDFs *and* one combined application PDF.

## Steps
| Step | Who | What |
|---|---|---|
| 1 | David | Rebuild both report pages by hand in Power BI Desktop (`Page 1`, `Page 2`). Decide whether to delete Claude's draft pages. |
| 2 | Claude | Screenshot David's pages and review them against the design rules (only if David asks for a review). |
| 3 | David | Export the report to PDF from Desktop (first time: Claude explains the clicks). |
| 4 | Claude | Add the final page screenshots to the README. |
| 5 | Claude, then David | Cover letter: say the project is finished, add one finding, check UNC Health's hospital count and description against its website, update the date. David reads it aloud and rewrites anything that doesn't sound like him. |
| 6 | David | Resume: remove highlights, final read. |
| 7 | Claude | Write a fact sheet (below) and check the README, resume, cover letter, report and interview guide against it. Fix mismatches. |
| 8 | Claude | Export resume and cover letter to PDF (Word), and combine cover letter + resume + David's transcript into one application PDF. |
| 9 | Claude, then David | Interview guide: 60-second summary (draft), a study section (numbers to know, self-quiz questions, "what I'd do next"). David rewrites every **DRAFT** answer in his own words. |
| 10 | Claude | Status section, commit, PR. David merges. |

## Fact sheet (every document must match)
| Fact | Value |
|---|---|
| Medicare inpatient discharges, NC, 2024 | 149,256 |
| Medicare payments | $2.03 billion ($2,028,382,664) |
| Hospitals with inpatient data / in the model | 78 / 122 |
| UNC Health share of discharges | 15.6% (23,256) |
| UNC Health hospitals (Medicare IDs) | 16 |
| UNC Health share of the Triangle | 39.5% (Duke's three hospitals: 35.7%) |
| UNC Health hospitals in the Charlotte metro | 0 |
| 10 largest hospitals' share of discharges | about 48% |
| Discharges at 4–5 star hospitals | UNC Health 81%, everyone else 51% |
| Lower UNC Health shares | arrhythmia (DRG 310) 4.6%, bypass surgery (DRG 236) 8.4% |
| DAX measures / SQL checks | 7 / 7 |

## Files to touch
- `README.md`, `docs/INTERVIEW_GUIDE.md`, `docs/images/` (new: report screenshots), this plan
- `powerbi/` (David's pages)
- `private/` (resume, cover letter, PDFs). Never committed.

## How we'll know it worked
- All seven items exist and every number in them matches the fact sheet.
- The application PDF opens as one file: cover letter, resume, transcript.
- David can give the 60-second summary and the 3-minute walkthrough without notes, and has rewritten every DRAFT answer.

## What I'll learn
- Exporting a Power BI report to PDF and what it leaves out (hidden pages and hover tooltips; the background image did export).
- Keeping one source of truth for numbers across several documents.

## Open questions
- ~~Keep or delete the draft pages?~~ Decided: the report has only the two final pages.
- Add a short project mention to the cover letter's second paragraph, or keep it to one sentence?

## Status (2026-12-19)
**Note:** the interview guide moved from `docs/` to `private/INTERVIEW_GUIDE.md`, so it's no longer in the repo. Older plans still mention the old path.

**Done**
- Final report pages committed, and screenshots added to the README (steps 1 and 4).
- Report exported to PDF by David, checked against the fact sheet (step 3).
- Cover letter and resume project text, fact sheet, interview guide study sheet and elevator speech drafted (parts of steps 5, 7 and 9).
- Resume and cover letter exported to PDF and combined into one file, without the transcript (steps 6 and 8). David adds the transcript himself.

**Next step**
- David: add the transcript to the application PDF, rewrite the DRAFT answers.
- PR for this branch; David merges.
