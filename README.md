# Prognostic factors for survival in advanced lung cancer

AI-assisted survival analysis (Kaplan–Meier and Cox proportional hazards).
DrPH group assignment, GDT500/3 Multivariable Analysis.

## Group members

| Name | Matric number |
|---|---|
| Dr. Mohd Sharif bin Mohd Ali | 24203196 |
| Dr. Nurul Nadjwa binti Mohamed Shokri | 24203297 |
| Dr. Lailatul Nur binti Noor Azmi | 24203200 |
| Dr. Nur Ainatun Nadrah binti Mizam | 24203207 |

## Research question

Which characteristics predict time to death among patients with advanced lung
cancer?

## Dataset

- **Source:** the North Central Cancer Treatment Group (NCCTG) advanced lung
  cancer study, distributed as `survival::lung` in the R package `survival`
  (Loprinzi et al., *J Clin Oncol* 1994;12:601–7). The original data are public
  and de-identified.
- **Data used here:** `data/lung_synthetic.csv`, a **synthetic** copy with the
  same 10 variables, types and coding (228 patients). No row is identical to a
  row of the real data. All results in this repository come from the
  synthetic data and do not describe real patients.
- **Outcome:** death from any cause (`status` 2 = dead, 1 = censored), time in
  days from study entry (converted to months in the analysis).
- **Variables:** see [`data/data_dictionary.md`](data/data_dictionary.md) for
  every raw and derived variable.

## Repository structure

```
README.md                  this file
report.qmd / report.html   analytic report (Part A): Objectives, Analysis,
                           Results, Interpretation, Summary
appendices/                Appendix A (AI workflow) and Appendix B (evaluation)
prompts/                   every prompt (Sub-appendix A1) and the redacted
                           session transcript
prompts/claude_memory/     memory notes Claude Code saved and reloaded
AGENTS.md                  instructions given to the AI assistant
implementation.md          step-by-step plan: work done and remaining
notes/verification_log.md  errors found, decisions and independent checks
notes/checks/              independent check scripts (run from this folder)
data/lung_synthetic.csv    synthetic data
data/data_dictionary.md    data dictionary
```

## How to reproduce

Tested with R 4.6.1 and Quarto 1.10.19 on macOS.

1. Install [R](https://cran.r-project.org/) and
   [Quarto](https://quarto.org/docs/get-started/). Older versions may work but
   have not been tested.
2. Install the R packages:

   ```r
   install.packages(c("survival", "survminer", "dplyr", "knitr", "rmarkdown"))
   ```

   Versions used: survival 3.8.6, survminer 0.5.2, dplyr 1.2.1, knitr 1.52,
   rmarkdown 2.32 (`splines` comes with base R).
3. Clone the repository and render the report from its top folder:

   ```bash
   quarto render report.qmd
   ```

   This writes `report.html`, a single self-contained file. The report reads
   `data/lung_synthetic.csv` by a relative path, so it must be rendered from
   the repository's top folder. It stops with an error if any recoded count
   does not match the raw data.

## Use of AI

The analysis code and text were drafted with Claude Code (Claude desktop app,
model Claude Opus 5.5) and checked by the group. The group made every analytic
decision. How the AI was set up and directed is described in Appendix A, and
how its output was verified is described in Appendix B and
`notes/verification_log.md`. `AGENTS.md` and `implementation.md` were written
after the analysis was complete; each says so at the top.

## Data governance

Only synthetic data are stored in this repository. No real patient data,
identifiable information, API keys or passwords are included.
