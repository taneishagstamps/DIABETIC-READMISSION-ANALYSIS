-- =====================================================================
-- Diabetic 30-day readmissions: cohort and cost analysis (SQLite)
-- Source table: diabetic_raw = UCI "Diabetes 130-US hospitals, 1999-2008"
--   (diabetic_data.csv, 101,766 encounters). Loaded by scripts/run_analysis.py.
-- Every query below is run by the script; results land in outputs/.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Clean staging table with flags used by every query
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS enc;
CREATE TABLE enc AS
WITH dx AS (
    SELECT r.*,
        -- ICD-9 numeric prefix of each diagnosis (V/E codes become NULL)
        CASE WHEN diag_1 GLOB '[0-9]*' THEN CAST(diag_1 AS REAL) END AS d1,
        CASE WHEN diag_2 GLOB '[0-9]*' THEN CAST(diag_2 AS REAL) END AS d2,
        CASE WHEN diag_3 GLOB '[0-9]*' THEN CAST(diag_3 AS REAL) END AS d3
    FROM diabetic_raw r
)
SELECT
    encounter_id,
    patient_nbr,
    age,
    CAST(admission_type_id AS INTEGER)        AS admission_type_id,
    CAST(discharge_disposition_id AS INTEGER) AS discharge_disposition_id,
    payer_code,
    CAST(num_medications AS INTEGER)          AS num_medications,
    CAST(time_in_hospital AS INTEGER)         AS time_in_hospital,
    readmitted,
    CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS readmit_30,

    -- A1C status: 'None' in the source means no test was done
    CASE WHEN A1Cresult = 'None' THEN 'Not tested'
         WHEN A1Cresult = 'Norm' THEN 'Normal (<7%)'
         WHEN A1Cresult = '>7'   THEN 'Elevated (7-8%)'
         WHEN A1Cresult = '>8'   THEN 'High (>8%)' END AS a1c_status,
    CASE WHEN A1Cresult = 'None' THEN 0 ELSE 1 END AS a1c_tested,

    CASE admission_type_id WHEN '1' THEN 'Emergency' WHEN '2' THEN 'Urgent'
         WHEN '3' THEN 'Elective' ELSE 'Other/unknown' END AS admission_type,

    -- Age bands from the source's 10-year brackets
    CASE WHEN age IN ('[70-80)','[80-90)','[90-100)') THEN 1 ELSE 0 END AS age_70_plus,
    CASE WHEN age = '[20-30)' THEN 1 ELSE 0 END AS age_20_30,

    -- Comorbidity groups found in any of the 3 diagnosis fields (ICD-9)
    CASE WHEN (d1 BETWEEN 390 AND 459.99 OR CAST(d1 AS INT) = 785)
           OR (d2 BETWEEN 390 AND 459.99 OR CAST(d2 AS INT) = 785)
           OR (d3 BETWEEN 390 AND 459.99 OR CAST(d3 AS INT) = 785) THEN 1 ELSE 0 END AS has_circulatory,
    CASE WHEN (d1 BETWEEN 460 AND 519.99 OR CAST(d1 AS INT) = 786)
           OR (d2 BETWEEN 460 AND 519.99 OR CAST(d2 AS INT) = 786)
           OR (d3 BETWEEN 460 AND 519.99 OR CAST(d3 AS INT) = 786) THEN 1 ELSE 0 END AS has_respiratory,
    CASE WHEN d1 BETWEEN 580 AND 589.99 OR d2 BETWEEN 580 AND 589.99
           OR d3 BETWEEN 580 AND 589.99 THEN 1 ELSE 0 END AS has_renal,

    -- Discharged to death or hospice: cannot be meaningfully readmitted
    CASE WHEN CAST(discharge_disposition_id AS INTEGER) IN (11,13,14,19,20,21)
         THEN 1 ELSE 0 END AS died_or_hospice
FROM dx;

ALTER TABLE enc ADD COLUMN comorbidity_groups INTEGER;
UPDATE enc SET comorbidity_groups = has_circulatory + has_respiratory + has_renal;

-- ---------------------------------------------------------------------
-- 2. Headline metric
-- ---------------------------------------------------------------------
-- [q_headline]
-- ---------------------------------------------------------------------
SELECT COUNT(*)                         AS encounters,
       COUNT(DISTINCT patient_nbr)      AS patients,
       SUM(readmit_30)                  AS readmissions_30d,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       -- sensitivity: drop discharges to death or hospice
       SUM(CASE WHEN died_or_hospice = 0 THEN 1 ELSE 0 END) AS eligible_encounters,
       ROUND(100.0 * SUM(CASE WHEN died_or_hospice = 0 THEN readmit_30 END)
             / SUM(CASE WHEN died_or_hospice = 0 THEN 1 ELSE 0 END), 2) AS eligible_rate_pct
FROM enc;

-- ---------------------------------------------------------------------
-- 3. Segment tables: rate, volume and share of all readmissions
-- ---------------------------------------------------------------------
-- [q_a1c]
SELECT a1c_status AS segment, COUNT(*) AS encounters,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM enc), 1) AS pct_of_encounters,
       SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       ROUND(100.0 * SUM(readmit_30) / (SELECT SUM(readmit_30) FROM enc), 1) AS pct_of_readmissions
FROM enc GROUP BY a1c_status ORDER BY encounters DESC;

-- [q_a1c_tested]
SELECT CASE a1c_tested WHEN 1 THEN 'Tested' ELSE 'Not tested' END AS segment,
       COUNT(*) AS encounters,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM enc), 1) AS pct_of_encounters,
       SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       ROUND(100.0 * SUM(readmit_30) / (SELECT SUM(readmit_30) FROM enc), 1) AS pct_of_readmissions
FROM enc GROUP BY a1c_tested ORDER BY encounters DESC;

-- [q_admission_type]
SELECT admission_type AS segment, COUNT(*) AS encounters,
       SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       ROUND(100.0 * SUM(readmit_30) / (SELECT SUM(readmit_30) FROM enc), 1) AS pct_of_readmissions
FROM enc GROUP BY admission_type ORDER BY encounters DESC;

-- [q_age]
SELECT age AS segment, COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       ROUND(100.0 * SUM(readmit_30) / (SELECT SUM(readmit_30) FROM enc), 1) AS pct_of_readmissions
FROM enc GROUP BY age ORDER BY age;

-- [q_comorbidity]
SELECT CASE WHEN comorbidity_groups >= 2 THEN '2+ groups'
            ELSE comorbidity_groups || ' group(s)' END AS segment,
       COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct
FROM enc GROUP BY 1 ORDER BY 1;

-- [q_payer]  (payer_code '?' = missing in the source)
SELECT CASE WHEN payer_code = 'MC' THEN 'Medicare'
            WHEN payer_code = 'MD' THEN 'Medicaid'
            WHEN payer_code = 'SP' THEN 'Self-pay'
            WHEN payer_code IN ('BC','HM','CP','CM','PO','CH','UN','MP','SI','DM','OG','OT','WC','FR')
                 THEN 'Commercial/other'
            ELSE 'Missing' END AS segment,
       COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct
FROM enc GROUP BY 1 ORDER BY encounters DESC;

-- [q_medications]
SELECT CASE WHEN num_medications < 5 THEN '1-4 meds'
            WHEN num_medications < 10 THEN '5-9 meds'
            WHEN num_medications < 15 THEN '10-14 meds'
            ELSE '15+ meds' END AS segment,
       COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct
FROM enc GROUP BY 1 ORDER BY MIN(num_medications);

-- ---------------------------------------------------------------------
-- 4. Priority cohorts, mutually exclusive (first match wins)
--    A: age 70+ with no A1C test
--    B: 2+ comorbidity groups (circulatory, respiratory, renal), not in A
--    C: age 20-29, not in A or B
-- ---------------------------------------------------------------------
-- [q_cohorts]
WITH c AS (
    SELECT *,
        CASE WHEN age_70_plus = 1 AND a1c_tested = 0 THEN 'A. Age 70+ with no A1C test'
             WHEN comorbidity_groups >= 2           THEN 'B. 2+ comorbidity groups'
             WHEN age_20_30 = 1                     THEN 'C. Age 20-29'
        END AS cohort
    FROM enc
)
SELECT cohort, COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0 * AVG(readmit_30), 2) AS readmit_rate_pct,
       ROUND(100.0 * SUM(readmit_30) / (SELECT SUM(readmit_30) FROM enc), 1) AS pct_of_readmissions
FROM c WHERE cohort IS NOT NULL GROUP BY cohort ORDER BY cohort;

-- [q_cohort_overlap]  (how the cohorts look before de-duplication)
SELECT 'Age 70+ no A1C (all)' AS cohort, COUNT(*) AS encounters, SUM(readmit_30) AS readmissions,
       ROUND(100.0*AVG(readmit_30),2) AS readmit_rate_pct FROM enc WHERE age_70_plus=1 AND a1c_tested=0
UNION ALL
SELECT '2+ comorbidity groups (all)', COUNT(*), SUM(readmit_30), ROUND(100.0*AVG(readmit_30),2)
FROM enc WHERE comorbidity_groups >= 2
UNION ALL
SELECT 'Age 20-29 (all)', COUNT(*), SUM(readmit_30), ROUND(100.0*AVG(readmit_30),2)
FROM enc WHERE age_20_30 = 1
UNION ALL
SELECT 'Age 20-29 with elevated A1C (>7%)', COUNT(*), SUM(readmit_30), ROUND(100.0*AVG(readmit_30),2)
FROM enc WHERE age_20_30 = 1 AND a1c_status IN ('Elevated (7-8%)','High (>8%)');
