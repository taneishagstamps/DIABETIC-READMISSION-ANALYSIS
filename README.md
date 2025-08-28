# Readmission Prediction & Cost Savings: Driving Better Outcomes for Diabetic Populations

## **Table of Contents**
[Project Background and Overview](https://github.com/taneishagstamps/DIABETIC-READMISSION-ANALYSIS/blob/main/README.md#table-of-contents)

[Executive Summary](https://github.com/taneishagstamps/DIABETIC-READMISSION-ANALYSIS/blob/main/README.md#executive-summary)

[Insights Deep Dive](https://github.com/taneishagstamps/DIABETIC-READMISSION-ANALYSIS/blob/main/README.md#insights-deep-dive)

[Recommendations](https://github.com/taneishagstamps/DIABETIC-READMISSION-ANALYSIS/blob/main/README.md#recommendations)

[Clarifying Questions, Assumptions, and Caveats](https://github.com/taneishagstamps/DIABETIC-READMISSION-ANALYSIS/blob/main/README.md#clarifying-questions-assumptions-and-caveats)


## Project Background and Overview

Riverbend Medical Center is a regional health system focused on improving outcomes for patients with chronic conditions through population health initiatives and value-based care strategies. As part of their effort to reduce avoidable hospital utilization, leadership at Riverbend became increasingly concerned about the clinical and financial impact of 30-day readmissions among diabetic inpatients. These unplanned returns not only disrupt continuity of care but also pose significant challenges under their risk-based contracts.

To support this initiative, I’m partnering with the Chief Medical Officer and VP of Population Health to conduct an analysis of diabetic readmissions across the system. My focus is on identifying patterns in readmission rates and volumes by patient age, A1C control status, admission type, and payer category. The goal is to surface high-risk cohorts that could benefit from targeted intervention programs and to estimate the financial opportunity of reducing preventable readmissions.


## Executive Summary

Diabetic readmissions at Riverbend Medical Center pose both a clinical and financial challenge. Across ~100K encounters, the 30-day readmission rate is ~11%, representing >$170M in annual costs at $15K per readmission episode. Most readmissions are clustered in a few high-risk cohorts — patients without A1C testing, emergency admissions, younger adult diabetics, and certain payer groups (notably Medicaid and Self-Pay). These concentrations indicate both data quality gaps (missing labs) and clinical process gaps (unmanaged acute conditions) that drive unnecessary utilization.

By targeting the top 15 patient segments identified through this analysis, Riverbend could prevent an estimated 1,800–2,500 readmission episodes annually, yielding $25–40M in potential savings under value-based contracts.

## Insights Deep Dive

### A1C Testing Gaps

- 83% of all diabetic encounters had no A1C test on record, and these patients showed a 30-day readmission rate of 11.4%. While this rate is only modestly higher than the overall average (~11%), the size of the group means it drives over 75% of all readmissions in the dataset.
- The absence of A1C testing is not random — it likely signals process breakdowns at admission (ED, inpatient intake) and may correlate with patients who are less consistently engaged in chronic disease management. The inability to track glycemic control in real-time hampers care teams’ ability to adjust treatment appropriately.
- This represents both a data quality issue and a clinical risk marker. Missing labs should be viewed as a high-risk signal, not simply as “unknown.”

### Admission Type

- Emergency admissions accounted for the largest proportion of readmissions, with an 11.5% readmission rate and contributing to more than half of the total volume of return visits.
- This indicates that many diabetic patients enter the hospital system in crisis mode, likely due to unmanaged chronic conditions, poor outpatient follow-up, or socioeconomic barriers. The ED is functioning as the entry point for ongoing disease management rather than a true safety net.
- Interventions focused on emergency admission workflows — such as standardized lab orders, diabetes-specific discharge bundles, and referrals to outpatient care — could directly reduce unnecessary returns.

### Age Distribution

- Patients aged 20–30 years had the highest readmission rate (14.2%), even higher than elderly groups. However, patients aged 70+ contributed the largest share of overall readmission costs because of higher encounter volumes and longer lengths of stay.
- Younger adults may have poorer adherence to disease management, less stable access to care, or psychosocial barriers (e.g., employment conflicts, insurance churn). Older adults, while slightly less likely to be readmitted on a percentage basis, still exert the largest absolute financial burden.

<img width="1632" height="480" alt="Financial Impact Overview" src="https://github.com/user-attachments/assets/2fc1465c-22b4-4f29-ac3c-ae6b504bf161" />

  
### Payer Group

- Medicaid (13.8%) and Self-Pay (14.3%) populations demonstrated higher readmission rates compared to Medicare (~11%) and Commercial (~10%).
- These differences highlight systemic inequities. Medicaid and Self-Pay patients are more likely to lack consistent primary care, face medication affordability issues, and have less robust social support. These social determinants directly increase the likelihood of unplanned returns.
- These payer groups represent not only clinical risk but also contractual financial exposure for Riverbend under risk-based arrangements.

### Comorbidities & Clinical Risk

- Patients with 2 or more comorbidities (cardiovascular, respiratory, renal) had readmission rates exceeding 15%, the highest among any subgroup. Cardiovascular conditions were especially predictive of readmission risk.
- Comorbidities compound the difficulty of post-discharge management, as patients face multiple overlapping care needs (e.g., heart failure and diabetes). Without active care coordination, they are likely to destabilize quickly.
- These patients represent high-yield targets for complex care management programs, particularly those that integrate cardiology and endocrinology care.

### Medication Management

- Patients with insulin changes or multi-drug adjustments showed elevated readmission rates. The transition period immediately after medication modifications is particularly risky, with poor follow-up leading to adverse events or poor glycemic control.
- These findings underscore a common challenge: the discharge process often introduces new medications or dosing regimens without adequate patient education or follow-up safeguards.


## Recommendations

### Data & Testing Gaps
- Standardize A1C testing at admission for all diabetic patients, embedding it in ED and inpatient order sets.
- Treat “Not Tested” status as a high-risk flag in reporting dashboards, prompting care management follow-up.
- Monitor and report A1C test completion rates by service line to identify workflow breakdowns.

### Emergency Admission Pathways
- Create ED diabetes order bundles (A1C + glucose, referrals, discharge checklist).
- Require care management referral for all diabetic patients discharged from the ED.
- Pilot an ED-to-clinic transition program where high-risk patients are routed to outpatient follow-up within 7 days.

### Population-Specific Interventions
- Young Adults (20–30): Launch diabetes education and digital engagement programs (texts/app nudges) to improve adherence.
- Older Adults (>70): Expand home health, telehealth monitoring, and multidisciplinary discharge planning.
- Track readmission reduction separately by cohort to refine interventions.

### Payer & Social Risk
- Collaborate with Medicaid MCOs to co-fund intensive follow-up or case management.
- Implement financial navigation services for Self-Pay patients (e.g., medication affordability support, social services referrals).
- Prioritize Medicaid and Self-Pay in targeted intervention programs, as their elevated risk drives avoidable utilization.

### Comorbidity & Clinical Complexity
- Build a comorbidity flag system (e.g., cardiovascular, respiratory, renal) into care dashboards.
- Enroll high-burden patients into complex care management programs integrating endocrinology, cardiology, and nephrology.
- Use readmission risk stratification models to proactively identify and follow up with these patients.

### Medication Transition Safety
- Require pharmacist review before discharge when insulin or multiple medication changes occur.
- Establish a 7-day follow-up protocol (telehealth or clinic visit) for all patients with regimen changes.
- Add medication-change alerts to the EHR to ensure care continuity across providers.

## Clarifying Questions, Assumptions, and Caveats
