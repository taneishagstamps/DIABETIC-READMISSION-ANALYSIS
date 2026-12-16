# Readmission Prediction & Cost Savings: Driving Better Outcomes for Diabetic Populations

**Tools:** SQL (SQLite), Python (pandas)

## Project Background and Overview

Riverbend Medical Center is a mock regional health system focused on improving outcomes for patients with chronic conditions through population health and value-based care. Leadership wanted to understand the clinical and financial impact of 30-day readmissions among diabetic inpatients, which disrupt continuity of care and add risk under value-based contracts.

Working as the analyst for the Chief Medical Officer and VP of Population Health, I analyzed diabetic readmissions by A1C testing, admission type, age, comorbidities and payer to find high-risk groups for targeted programs and to estimate the financial opportunity of reducing preventable readmissions.

The analysis uses a public dataset (see [Data](#data)), so Riverbend is a framing for the case study, not a real organization.

## Executive Summary

Across 101,766 diabetic inpatient encounters from 130 US hospitals (1999–2008), the 30-day readmission rate is **11.2%**: 11,357 readmissions, or about **$170M over 10 years** at $15K each (about $17M a year).

The clearest gap is A1C testing: **83% of encounters had no A1C test**, and that group accounts for **85% of readmissions**, readmitting at 11.4% vs 9.8% for tested patients.

A program aimed at three priority cohorts (about 5,200 discharges a year) that cut their readmissions by 25% would prevent about **156 readmissions and save $2.3M a year**. At an assumed $250 per enrolled patient, that is $1.0M in net savings (about **79% ROI**), and the program breaks even at up to about **$446 per patient**.

## Insights Deep Dive

### A1C Testing Gaps
- 83.3% of encounters had no A1C test on record. They readmitted at 11.4%, compared with 9.8% for patients who were tested, and they make up 85.2% of all readmissions.
- Tested patients had lower rates whatever the result (9.7%–10.1%), so the test itself, and the attention that comes with it, may matter more than the value.
- Missing labs should be treated as a risk signal, not just "unknown."

### Admission Type
- Emergency admissions readmitted at 11.5% and account for 54.8% of readmissions, compared with 10.4% for elective admissions.
- Many diabetic patients enter in crisis, which points to gaps in outpatient follow-up.

### Age
- Ages 20–29 had the highest rate (14.2%), but it is a small group: 1,657 encounters and 236 readmissions over 10 years.
- Ages 70+ readmitted at 11.1%–12.1% and account for 48% of readmissions, so they carry most of the cost.

### Prior Hospital Use and Medications
- Patients with 2+ inpatient stays in the prior year readmitted at 21.4%, the strongest single signal in the data.
- Patients on 15+ medications readmitted at 12.4%, compared with 7.5% for those on 1–4.

### Comorbidities
- Patients with 2+ comorbidity groups (circulatory, respiratory, renal) readmitted at 11.8%, slightly above the 11.2% average.

### Payer
- Medicare 11.7%, Medicaid 11.8%, self-pay 10.2%, commercial/other 9.7%. Payer is missing for 40% of encounters (11.5%), so payer comparisons should be read with care.

## Business Case

Three priority cohorts, made mutually exclusive so no readmission is counted twice:

- **A.** Age 70+ with no A1C test
- **B.** 2+ comorbidity groups (not in A)
- **C.** Age 20–29 (not in A or B)

**Assumptions:** $15,000 per readmission; the program prevents 25% of each cohort's readmissions (15% in the low case); program cost $250 per enrolled discharge (care transitions call, pharmacist medication review and 7-day follow-up); annual figures are 10-year totals divided by 10.

| Cohort | Discharges a year | Readmissions a year | Prevented (25%) | Gross savings | Program cost | Net | ROI | Break-even cost per discharge |
|---|---|---|---|---|---|---|---|---|
| A. Age 70+, no A1C | 3,995 | 479 | 120 | $1.79M | $1.00M | $0.80M | 80% | $449 |
| B. 2+ comorbidity groups | 1,083 | 122 | 30 | $0.46M | $0.27M | $0.19M | 69% | $422 |
| C. Age 20–29 | 160 | 23 | 6 | $0.09M | $0.04M | $0.05M | 114% | $534 |
| **Total** | **5,238** | **623** | **156** | **$2.34M** | **$1.31M** | **$1.03M** | **79%** | **$446** |

At a 15% reduction, the three cohorts save $1.40M a year, net $0.09M (about 7% ROI). ROI is net return: (savings − cost) ÷ cost.

## Recommendations

### A1C Testing
- Standardize A1C testing at admission for all diabetic patients, built into ED and inpatient order sets.
- Flag "not tested" as a risk marker in reporting dashboards and track completion by service line.

### Emergency Admissions
- Create ED diabetes order bundles (A1C, glucose, referrals, discharge checklist).
- Route high-risk patients to outpatient follow-up within 7 days of discharge.

### Older Adults and Frequent Users
- For patients 70+ and those with recent inpatient stays, expand home health, telehealth monitoring and multidisciplinary discharge planning.

### Medication Transitions
- Require pharmacist review before discharge when insulin or several medications change, with a 7-day follow-up.

### Measurement
- Track readmissions separately for each cohort to confirm the program's effect before scaling.

## Data

- **Source:** UCI Machine Learning Repository, [Diabetes 130-US Hospitals for Years 1999–2008](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008) (Strack et al., 2014), CC BY 4.0. File `diabetic_data.csv`: 101,766 encounters, 71,518 patients.
- The data covers 10 years and 130 hospitals and has no dates, so totals are 10-year totals and annual figures assume an even spread.
- Encounters are counted, not patients. Excluding discharges to death or hospice moves the rate from 11.2% to 11.4%.

## Definitions

- **30-day readmission:** `readmitted = '<30'`.
- **No A1C test:** `A1Cresult = 'None'`.
- **Emergency admission:** `admission_type_id = 1`.
- **Comorbidity groups:** ICD-9 codes in any of `diag_1`–`diag_3`: circulatory (390–459, 785), respiratory (460–519, 786), renal (580–589).

## How to Run

1. Download `diabetic_data.csv` from the UCI page above and save it as `data/diabetic_data.csv`.
2. `pip install -r requirements.txt`
3. `python3 scripts/run_analysis.py`

`sql/readmission_analysis.sql` holds every query; the script loads the CSV into SQLite, runs them and writes the results to `outputs/` (one CSV per query, `business_case.csv` and `metrics.json`). Assumptions sit at the top of the script.

## Revision Note (December 2026)

An earlier version of this analysis overstated several figures. All numbers are now recomputed from the data:

| Figure | Earlier version | Recomputed |
|---|---|---|
| Readmission cost | >$170M a year | $170M over 10 years (~$17M a year) |
| No-A1C share of readmissions | over 75% | 85% |
| 2+ comorbidities rate | over 15% | 11.8% |
| Medicaid / self-pay rate | 13.8% / 14.3% | 11.8% / 10.2% |
| Preventable readmissions | 1,800–2,500 a year | ~156 a year (3 cohorts, 25% reduction) |
| Savings | $25–40M | $2.3M a year |

## Caveats

- Public, de-identified data from 1999–2008; results describe that data, not a real health system today.
- Cost per readmission, reduction rates and program cost are planning assumptions.
