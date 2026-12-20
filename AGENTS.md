# AGENTS.md: instructions for AI assistants

> **When this file was written.** It was created on 20 December 2026, *after*
> Steps 1–3 of the analysis were complete. During those steps the same rules
> were given to the AI step by step in chat prompts, not read from this file.
> This file records the rules actually followed so that any later session
> (and the marker) can see them in one place. See `implementation.md` for the
> plan and `notes/verification_log.md` for the checks.

## 1. Project

- **Task:** DrPH group assignment, *AI-Assisted Survival Analysis Report*
  (Kaplan–Meier and Cox proportional hazards). The brief (the
  lecturer's document) is kept outside the repository, in the parent folder,
  and is not published.
- **Question:** Which characteristics predict time to death among patients
  with advanced lung cancer?
- **Deliverables:** `report.qmd` (five sections, ≤ 1,000 words), Appendix A
  (AI workflow, ≤ 800 words), Appendix B (evaluation), README, data
  dictionary, and synthetic data, in a public GitHub repository.
- **Deadline:** Sunday 20 December 2026, 4:00 pm (MYT).

## 2. Environment

| Item | Setting |
|---|---|
| AI assistant | Claude Code in the Claude desktop app (Code tab); model Claude Opus 5.5 (`claude-opus-5-5`) |
| R IDEs (group) | Positron and RStudio (members used both) |
| R | 4.6.1; packages `survival` 3.8.6, `survminer` 0.5.2, `dplyr`, `knitr`; base `splines` |
| Reporting | Quarto, rendered to self-contained HTML (`embed-resources: true`) |

## 3. Data rules (non-negotiable)

1. Use **only** `data/lung_synthetic.csv` (synthetic copy of
   `survival::lung`). Never load, paste or upload real patient data.
2. The repository is **public**. Never write names, emails, matric numbers,
   API keys or tokens into analysis files, prompts or transcripts. Redact
   transcripts before they are added to `prompts/`.
3. Do not send project data or personal details to any external service.
4. Do not install packages, download files, run `git commit` or `git push`
   without the group's explicit approval in chat.

## 4. How to work with the group

1. **Work one step at a time.** The group states the scope of each step
   (e.g. "Step 2c (Assume)"). Do only that step.
2. **Ask before assuming.** Coding, variable handling, functional form,
   missing-data strategy and model choice are the group's decisions. Present
   the finding and a recommendation with reasons, then wait for an explicit
   "yes" before changing anything.
3. **Flag conflicts.** If a new instruction contradicts an earlier agreed
   decision, say so and ask which one to follow. Do not silently pick one.
4. **Say what was not done or not verified.**

## 5. Analysis conventions (agreed)

| Topic | Convention |
|---|---|
| Event | `event = 1` if `status == 2` (died), `0` if `status == 1` (censored) |
| Time | Months since study entry: `time_m = time / 30.4375` |
| Censoring | Alive at last contact; assumed non-informative |
| Sex | Factor; Male = reference |
| ECOG | `ph.ecog` grouped as 0 (ref), 1, 2–3 (score 3, n = 4, merged with 2) |
| Age | Groups <60 (ref), 60–69, ≥70 (`age_grp`); spline (3 df) and linear age as sensitivity analyses |
| Karnofsky | Per 10 points (`ph_karno10`, `pat_karno10`) |
| Candidates | Pre-specified: age group, sex, ECOG, patient Karnofsky, weight loss; plus any variable with simple Cox p < 0.25 |
| Selection | Likelihood-ratio tests on one fixed complete-case set; backward removal p > 0.10, forward entry p < 0.05 |
| Final model | Age group + sex + ECOG (group decision); refitted on all complete cases for those variables |
| Interactions | Two-way, kept only if LR p < 0.05 |
| Ties | Efron (Breslow as sensitivity analysis) |
| PH check | `cox.zph` (KM transform) and scaled Schoenfeld plots, one per coefficient |
| Significance | Two-sided α = 0.05 |

## 6. Verification rules

1. **No hand-typed numbers in the report.** Every number in the text is
   inline R (`` `r ...` ``).
2. **Recompute independently.** Before a result goes into the report, re-run
   it in a separate scratch script (and by hand where feasible, e.g. a
   hand-coded product-limit estimator) and compare.
3. **Check the rendered output, not only the code.** After every render:
   search the HTML for `<U+` escape codes and unresolved `?@` cross-references,
   view every figure, and compare every number in the text with the tables.
4. **Log every bug** (what, how found, fix, status) in
   `notes/verification_log.md`. That file feeds Appendix B.

## 7. Reporting conventions

- Five sections: Objectives, Analysis, Results, Interpretation, Summary.
- Main text ≤ 1,000 words **including headings** (excluding title, tables,
  figures, captions, code, equation). State the count at the end.
- Analysis = methods only; Results = findings only; Interpretation = meaning
  and limitations. Do not repeat a number in two sections unless necessary.
- Cross-reference every table and figure (`@tbl-…`, `@fig-…`).
- knitr runs in a non-UTF-8 locale. In `kable()` cells and table captions use
  HTML entities (`&ndash;`, `&ge;`, `&times;`); in plot labels use `\u`
  escapes (`"2\u20133"`); in LaTeX use plain ASCII.

## 8. File layout

```
AGENTS.md                  this file
implementation.md          plan: steps done and remaining
report.qmd / report.html   analytic report (Part A)
data/lung_synthetic.csv    synthetic data (only data used)
data/data_dictionary.md    every variable, raw and derived
notes/verification_log.md  bugs, decisions, independent checks
notes/checks/              independent check scripts (run from project root)
prompts/claude_memory/     Claude Code memory notes (redacted copies)
appendices/                Appendix A and B (.qmd + .html)
prompts/                   every prompt and the redacted session transcript
```
