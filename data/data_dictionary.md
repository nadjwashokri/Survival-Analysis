# Data dictionary

**Source:** `survival::lung`, the North Central Cancer Treatment Group (NCCTG)
advanced lung cancer study (Loprinzi et al., *J Clin Oncol* 1994;12:601–7),
shipped with the R package `survival` (Therneau, 2026; version 3.8-6). The data are public and
de-identified, with 228 patients and 10 variables.

**Synthetic copy:** `data/lung_synthetic.csv` has the same 10
columns, types and coding as the real data. No row is identical to a row of
`survival::lung` (checked by exact row matching: 0 of 228).

## Raw variables (as supplied)

| Variable | Type | Description | Values / units | Missing (real data) | Used in analysis |
|---|---|---|---|---:|---|
| `inst` | integer | Institution code | 1–33 | 1 | No |
| `time` | integer | Survival time from study entry to death or last contact | days | 0 | Yes → `time_m` |
| `status` | integer | Status at last contact | 1 = censored (alive), 2 = dead | 0 | Yes → `event` |
| `age` | integer | Age at entry | years | 0 | Yes |
| `sex` | integer | Sex | 1 = male, 2 = female | 0 | Yes |
| `ph.ecog` | integer | ECOG performance score, physician-rated | 0 = asymptomatic; 1 = symptomatic but ambulatory; 2 = in bed < 50% of day; 3 = in bed > 50%; 4 = bedbound | 1 | Yes → `ecog` |
| `ph.karno` | integer | Karnofsky performance score, physician-rated | 0 (bad) – 100 (good) | 1 | Descriptive only |
| `pat.karno` | integer | Karnofsky performance score, patient-rated | 0 – 100 | 3 | Descriptive only |
| `meal.cal` | integer | Calories consumed at meals | kcal | 47 | Descriptive only |
| `wt.loss` | integer | Weight loss in the last six months | pounds (negative = weight gain) | 14 | Yes |

## Derived variables (created in the `data` chunk of `report.qmd`)

| Variable | Derivation | Values |
|---|---|---|
| `time_m` | `time / 30.4375` | months |
| `event` | `status == 2` | 1 = died, 0 = censored |
| `sex` | factor of `sex` | Male (reference), Female |
| `ecog` | `ph.ecog`, with 3 merged into 2 (four patients scored 3) | "0" (reference), "1", "2-3" |
| `age_grp` | `age` grouped at 60 and 70 years | "<60" (reference), "60-69", "70+" |
| `ph_karno10`, `pat_karno10` | `ph.karno / 10`, `pat.karno / 10` | per 10 points |
| `meal_cal100` | `meal.cal / 100` | per 100 kcal |

## Analysis definitions
- **Event:** death from any cause.
- **Time origin:** study entry (enrolment).
- **Censoring:** alive at last contact (administrative end of follow-up or loss to follow-up).
- **Time scale:** months since entry.
