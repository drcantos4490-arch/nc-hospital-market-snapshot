-- Mart: the fact table, one row per hospital x DRG (grain), Medicare inpatient data year 2024.
-- Holds only keys (ccn, drg_code) and numbers; names and labels live in the dimensions.
-- total_medicare_payment lets Power BI compute a weighted average: SUM(total) / SUM(discharges).
CREATE OR REPLACE TABLE marts.fact_inpatient_drg AS
WITH inpatient AS (
    SELECT *
    FROM staging.stg_inpatient_drg
)
SELECT
    ccn,
    drg_code,
    total_discharges,
    avg_submitted_charge,
    avg_total_payment,
    avg_medicare_payment,
    total_medicare_payment
FROM inpatient
ORDER BY ccn, drg_code;
