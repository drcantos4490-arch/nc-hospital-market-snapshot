# Phase 5: Wrap-up

## Goal
Finish the project so it can go into an application and an interview. "Done" means six things, as David defined them:
1. A polished GitHub README
2. A polished PDF resume
3. A polished PDF cover letter
4. A polished PDF of the Power BI report
5. All of the above agree with each other
6. A thorough interview guide to study from and explain the project
7. An elevator speech for "Tell me about yourself", in the interview guide (modeled on one a friend wrote that David likes)

## Where each item stands (2026-12-06)
| # | Item | Status | What's missing |
|---|---|---|---|
| 1 | README | Written and merged | Screenshots of the final report pages |
| 2 | Resume | Project section updated (`private/`, Word) | Remove the two yellow highlights, final read, export PDF |
| 3 | Cover letter | Drafted (`private/`, Word) | Still says the project is "currently building"; no finding; check the UNC Health facts; update the date |
| 4 | Report PDF | Claude's draft pages exist; David's rebuild started | David's hand-built pages, then export |
| 5 | Alignment | Not checked | One fact sheet, every document checked against it |
| 6 | Interview guide | Phases 1–4 written | 60-second summary, DRAFT answers rewritten by David, a study section |
| 7 | Elevator speech | Drafted in the interview guide (full and 30-second versions) | David checks the flagged facts and rewrites it in his own words |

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
- All six items exist and every number in them matches the fact sheet.
- The application PDF opens as one file: cover letter, resume, transcript.
- David can give the 60-second summary and the 3-minute walkthrough without notes, and has rewritten every DRAFT answer.

## What I'll learn
- Exporting a Power BI report to PDF and what it leaves out (background images, hidden pages).
- Keeping one source of truth for numbers across several documents.

## Open questions
- Keep Claude's draft pages in the `.pbip` (hidden) or delete them once David's pages are done? Hidden pages are left out of the PDF either way.
- Add a short project mention to the cover letter's second paragraph, or keep it to one sentence?
