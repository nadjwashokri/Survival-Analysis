# Verification log

Record of errors, weaknesses and risky suggestions found while building
`report.qmd` with the AI assistant, and how each was handled. Source material
for Appendix B (Findings).

Status: **Fixed** = corrected in code or files; **Resolved** = decision made
by the group; **Noted** = kept, but reported as a limitation.

## Bugs and errors

| # | Step | What was wrong | How it was found | Action | Status |
|---|---|---|---|---|---|
| 1 | 2a | `data_dictionary.md` said only one patient had ECOG 3; the synthetic data have 4 (the text described the real `survival::lung`). | Tabulated `ph.ecog` in the CSV and compared with the dictionary | The group edited line 36 to "four patients" | Fixed |
| 2 | 2a | Dictionary gave paths that do not exist (`data/synthetic/lung_synthetic.csv`, `R/02_make_synthetic.R`, `R/functions.R`). | Listed folder contents against the dictionary | Paths changed to the files that exist; derivations now point to the `data` chunk of `report.qmd` | Fixed |
| 3 | 2a | Dictionary listed derived variables the code never creates (`id`, `time_d`, `ph_karno`, `pat_karno`, `meal_cal`, `wt_loss`). | Compared the dictionary with the `data` chunk | Removed; later added the variables that are created (`age_grp`, `*_karno10`, `meal_cal100`) | Fixed |
| 4 | 2a | Dictionary said "no real row is copied" without evidence. | Claim not yet checked | Exact row matching against `survival::lung`: 0 of 228 rows identical; evidence added to the dictionary | Fixed |
| 5 | 2a | `survminer` not installed, so the report could not render. | Render check | Installed `survminer` 0.5.2 from CRAN (with the group's approval) | Fixed |
| 6 | 2b | Median weight loss shown as "8"; the true value is 8.5 (`%.0f` rounding). | Compared the rendered table with an independent `quantile()` call | Median/IQR formatter takes a `digits` argument; weight loss uses 1 decimal | Fixed |
| 7 | 2b–2e | Non-ASCII characters (–, ≥, ², ×) shown as `<U+2013>` etc. in `kable` cells, table captions, plot labels and the LaTeX equation. Cause: knitr runs in a non-UTF-8 locale. | Searched the rendered HTML for `<U+` after every render | HTML entities (`&ndash;`, `&ge;`, `&times;`) in tables; `\u` escapes in plot labels; plain hyphen in the equation | Fixed |
| 8 | 2b | Number-at-risk table not aligned with the KM time axis; one version drew a broken glyph. | Visual check of the extracted PNG | Default `survminer` table theme with a blank y-axis title | Fixed |
| 9 | 2d | Selection table printed row names (`…1`, `…2`). | Read the rendered table | `row.names = FALSE` | Fixed |
| 10 | 2d | KM plot label read "Log-rank p = <0.001". | Visual check | Label switches to "p < 0.001" when needed | Fixed |
| 11 | 2e | Text said the Schoenfeld curves "were flat"; the age 60–69 curve dips (band still includes the coefficient). | Visual check against the wording | Reworded to "no systematic trend over time" | Fixed |
| 11a | Interp. | Draft limitation reused the Step 2c counts (15 excluded, 14 died) for "the complete-case analysis"; the final model lost only 1 patient and selection lost 19 (17 died). | Checked which sample each inline object referred to before rendering; recounted independently | Sentence now refers to the selection sample (19 excluded, 17 died) and the final model (1 excluded) | Fixed |
| 11b | Interp. | En dash inside inline `sprintf()` shown as `<U+2013>`; the median was worded as if every death was observed. | Searched the rendered HTML; read the wording against the KM method | `&ndash;`; "An estimated half of the patients died within..." | Fixed |
| 11c | App. B | Data dictionary cited the `survival` package as "Therneau, 2024"; the installed version 3.8-6 gives 2026 (`citation("survival")`). A date written from memory, not checked. | Reference check against the package's own citation and help files | Corrected to "Therneau, 2026; version 3.8-6". The Loprinzi et al. (1994) reference was checked against `?lung` and is correct | Fixed |

## Analytic decisions and conflicts

| # | Step | Issue | Resolution | Status |
|---|---|---|---|---|
| 12 | 2c | Age was not linear (spline vs linear LR p = 0.028; flat to ~70, then rising). | Step 2c: spline agreed. Step 2d: age group (<60, 60–69, ≥70) chosen for the main model, with spline and linear age as sensitivity analyses | Resolved |
| 13 | 2c | Physician Karnofsky correlated with ECOG (ρ = −0.84). | Step 2c: exclude. Step 2d: the group chose to let both Karnofsky scores enter selection; both dropped once ECOG was in | Resolved |
| 14 | 2c | 14 of the 15 patients excluded for missing data died (vs 68% of those included), so the missing data may not be random. | Complete-case analysis, plus a sensitivity model with weight loss (n = 213) | Noted (limitation) |
| 15 | 2d | Step 2d asked for "age group", which conflicted with the agreed spline. | Asked the group before fitting; age group chosen | Resolved |
| 16 | 2d | Backward (keeps age group, p = 0.073 < 0.10) and forward (rejects it, p = 0.073 > 0.05) selection disagreed. Cause: different entry and removal thresholds. | Group kept age group: established prognostic factor; AIC 1450.0 vs 1451.5 | Resolved |
| 17 | 2e | Spline age fits better than age group (AIC 1443.5 vs 1450.0). | Sex and ECOG HRs unchanged; spline gives HR 1.78 for 75 vs 55 years, the same conclusion | Noted |
| 18 | 2e | Robust SE clustered by institution uses only 18 clusters and drops 1 patient with missing `inst`; robust SEs are unreliable with few clusters. | Reported as a sensitivity analysis only | Noted |
| 19 | 2e | 24 patients exceed the dfbeta cut-off 2/√n, but the maximum is 0.26. Removing the 5 most influential changes HRs by up to 17%, never in direction. | No exclusions | Noted |

## Independent checks performed

| Check | Method | Result |
|---|---|---|
| Event/censoring recode | Cross-tabulated `status` against `event`; counted deaths, censored and ECOG groups in raw vs derived data; `stopifnot()` checks inside the report | All match (159 deaths, 69 censored) |
| Time conversion | `time_m × 30.4375` against `time` | Max difference 1e-13 |
| KM estimates | Hand-coded product-limit estimator (no `survfit`) | Median 11.1 months; S(6) = 70.4%, S(12) = 46.8%, S(24) = 15.0%, identical |
| Descriptive statistics | Separate base-R calculations | Identical |
| Log-rank, simple and multiple Cox, selection, interactions | Independent scratch script outside the report | All values identical |
| PH tests, Wald tests, sensitivity HRs | Independent scratch script | All values identical |
| Spline contrast (75 vs 55) | Model-matrix contrast compared with `predict()` | Identical (HR 1.78) |
| Rendering | `quarto render` after every step; searched HTML for escape codes; viewed every figure | Renders without error |
| Textbook reproduction: KM | Our `survfit()` code run on the remission data in Kleinbaum & Klein (2012, p. 32) | Group 1 KM estimates identical to the book (p. 65) to 4 decimals |
| Textbook reproduction: log-rank | `survdiff()` and a hand-coded log-rank (book formula, p. 70) | χ² = 16.793, as printed (p. 71); O − E = 10.25 vs 10.26 (rounding); variance 6.257 vs 6.2685 printed |
| Textbook reproduction: Cox | `coxph()` with Breslow ties on the same data | All 3 models match the book's Stata output (p. 101) to 3 decimals; interaction LR 0.427 vs 0.428. With R's default Efron ties the HRs differ (e.g. 4.82 vs 4.52), as the book warns (p. 635) |
| Textbook PH test | Harrell–Lee test as described in the book (p. 182) | p = 0.98 and 0.91 vs 0.917 and 0.944 printed; same conclusion (PH holds) |
| Confounding check (Kleinbaum & Klein, p. 106) | Crude vs adjusted HRs in our final model | Changes of 3–17%; largest for ECOG 2–3 (1.99 to 2.33) and age ≥70 (1.34 to 1.54) |
| Second textbook (Musa et al., 2024, ch. 11) | `cox.zph` with rank transform; dfbetas rule \|dfbetas\| > 1; AIC `step()` selection | Rank global p = 0.79; no patient above 1 (max 0.26); AIC backward, forward and both all select age group + sex + ECOG |
| Human re-run in Positron (20 Dec) | A group member re-ran `report.qmd` in Positron, outside Claude Code and without the AI | Results the same as the AI's render |
