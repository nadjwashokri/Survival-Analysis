# Implementation plan

> **When this file was written.** It was created on 20 December 2026, *after*
> Steps 1–3 were complete. Part 1 records what was actually done, in order,
> including decisions and checks. Part 2 is the forward plan for the remaining
> work. The rules the AI followed are in `AGENTS.md`; every bug and check is in
> `notes/verification_log.md`.

## Workflow

Each step follows the same loop: the group writes a scoped prompt, the AI
proposes or computes, the results are verified independently, the group
decides, and only then is `report.qmd` changed and re-rendered.

```mermaid
flowchart TD
    A[Group: scoped prompt for one step] --> B[AI: read files, run checks in a scratch script]
    B --> C{Decision needed?}
    C -- yes --> D[AI: findings + recommendation] --> E[Group: approve / choose] --> F
    C -- no --> F[AI: edit report.qmd, inline R only]
    F --> G[Render to HTML]
    G --> H[Verify: recompute independently, compare text vs tables, view figures, search for escape codes]
    H -- bug --> I[Fix + log in notes/verification_log.md] --> G
    H -- clean --> J[Report to group; next step]
```

## Part 1: completed steps

| Step | Scope | Key decisions (who) | Verification | Output |
|---|---|---|---|---|
| 1 | Read brief and data structure; draft Objectives | Event = death (`status` 2), censored = `status` 1; time from entry in months; candidate factors; KM groups (group confirmed all four) | Distinct values and missingness checked in R | Objectives section; `report.qmd` skeleton |
| 2a | Setup and data chunks; data preparation | Recode as agreed; ECOG 0/1/2–3 | Recoded counts cross-tabulated against raw data; `stopifnot()` checks in the report; data dictionary corrected (ECOG 3 count, paths, derived variables, 0/228 rows identical to real data) | Data chunk; preparation paragraph |
| 2b | Descriptive table; overall KM; median and 6/12/24-month survival | Mean (SD) for age, median (IQR) for skewed variables (based on skewness) | Hand-coded product-limit estimator matched `survfit`; formatting bugs fixed (8.5 shown as 8, escape codes, risk-table alignment) | `@tbl-desc`, `@fig-km-overall`, `@tbl-surv` |
| 2c | Pre-model checks | Group agreed: keep ECOG grouping; complete cases; spline for age (later revised in 2d) | Category sizes, missingness, Spearman correlations (ECOG vs physician Karnofsky ρ = −0.84), martingale and spline for age (non-linear p = 0.028), log-minus-log plots | `@tbl-categories`, `@tbl-missing`, `@tbl-cor`, `@fig-age-linearity`, `@fig-lml` |
| 2d | KM by group, log-rank, simple Cox, backward vs forward selection, interactions | Group chose age groups <60/60–69/≥70 in the main model; both Karnofsky scores enter selection; final model = age group + sex + ECOG (backward result) | Every estimate recomputed in a separate scratch script; selection disagreement explained (thresholds 0.10 vs 0.05) | `@fig-km-sex/-ecog/-age`, `@tbl-logrank`, `@tbl-simple-cox`, `@tbl-selection`, `@tbl-interactions` |
| 2e | PH, residuals, influence, fit, final table, equation, sensitivity | Sensitivity (a) spline age, (b) linear age, (c) + weight loss, (d) Breslow, (e) robust SE by institution | `cox.zph` global p = 0.80; dfbetas ≤ 0.26; spline contrast checked against `predict()`; all values matched the scratch run | `@tbl-final-cox`, equation, `@tbl-zph`, `@fig-schoenfeld`, `@fig-resid`, `@tbl-sens`; `notes/verification_log.md` started |
| 3 | Results, Interpretation, Summary; word limit | Results as four labelled paragraphs; Analysis = methods only; headings count towards the limit (group) | Every text number matched against the tables; missing-data counts error caught and fixed (19 excluded / 17 died, not 15/14) | Complete report: 987 words including headings |
| — | Documentation and folder layout | AGENTS.md (AI instructions) and this file, both dated; folders reorganised (group) | Report re-rendered after the move and compared with the previous output | `AGENTS.md`, `implementation.md`, `data/`, `docs/`, `notes/`, `appendices/`, `prompts/` |

## Part 2: remaining work

Deadline: **today, 20 December 2026, 4:00 pm MYT.** Steps are in order of
priority.

| # | Task | Owner | Done when |
|---|---|---|---|
| R1 | **README.md**: all member names and matric numbers; dataset description (synthetic copy of `survival::lung`, 228 × 10); how to reproduce (R 4.6.1, packages, `quarto render report.qmd`); folder map | Group supplies names; AI drafts | README lists every member and a fresh clone renders |
| R2 | **Appendix A** (`appendices/appendix_a_workflow.qmd`, ≤ 800 words): environment (section 2 of AGENTS.md), context and data protection, prompting strategy with 3–5 key prompts, workflow architecture with the diagram above | AI drafts; group edits | Covers all four elements; diagram renders; word count stated |
| R3 | **Prompts sub-appendix** (`prompts/`): the step prompts (1, 2a–2e, 3) and the session transcript | Group exports; AI helps redact | No names, emails or other personal details; not counted in the word limit |
| R4 | **Appendix B** (`appendices/appendix_b_evaluation.qmd`): verification strategy, findings (from the verification log), self-assessment against the 100-mark rubric, short reflection | AI drafts from the log; group writes the self-scores and reflection | Every finding traceable to the log; honest scores with justifications |
| R5 | **Render all** `.qmd` files from a clean state | AI | All HTML files render without errors or escape codes |
| R6 | **Pre-push check**: no real data; no identifiable information (transcripts too); no keys; `.gitignore` for `.DS_Store`, `.Rhistory`, `*_files/`; decide whether the lecturer's brief (`docs/`) should be public | Group, with AI checklist | Every file reviewed by a group member |
| R7 | **Push** to one public GitHub repository | Group | Repository public, README visible |
| R8 | **Submit** the repository URL | Group | Submitted before 4:00 pm MYT |

### Progress (20 December 2026)

| # | Status |
|---|---|
| R1 README | **Done.** Members, matric numbers, course code (GDT500/3); reproduction tested on a fresh copy (identical output) |
| R2 Appendix A | **Drafted:** `appendices/appendix_a_workflow.qmd`, 797 words; diagram renders. Group to review wording |
| R3 Prompts | **Done:** every prompt and reply in `prompts/step_prompts.md` (Sub-appendix A1); full session exported, converted to Markdown and redacted as `prompts/session_transcript.md` |
| R4 Appendix B | **Drafted:** `appendices/appendix_b_evaluation.qmd`; textbook cross-checks (Kleinbaum & Klein 2012; Musa et al. 2024); check scripts in `notes/checks/`. Self-assessment scores agreed by the group (89/100) |
| R5 Render all | **Done.** Report and both appendices render without errors or warnings; fresh-copy render gives identical text; all 5 check scripts run |
| R6 Pre-push check | **Done** (20 Dec): no emails, local paths, keys or ID numbers; names/matric numbers only in README and title blocks; draft comment removed from `report.qmd`; `.gitignore` added. Brief moved out of the repo; memory notes copied to `prompts/claude_memory/`. Open: transcript (R3) |
| R7 Push | Group ran `git init` and created the GitHub repository; the AI committed and pushed on the group's instruction ("Push to github"), using the GitHub no-reply email |
| R8 Submit | Group: submit the repository URL before 4 pm |

## Open points for the group

1. **Brief in a public repo:** *Resolved 20 Dec:* the group chose to keep the
   lecturer's brief out of the repository; it was moved to the parent folder
   and `docs/` removed.
2. **Transcripts:** *Resolved 20 Dec:* the transcript was exported, and the
   email address, user name, local paths, session IDs, textbook extracts and
   brief extracts were removed before it was committed.
3. **Appendix A must say** that AGENTS.md and this file were written after the
   analysis (as stated at the top of both).
