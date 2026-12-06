-- Mart: the DRG dimension, one row per Diagnosis Related Group (the condition or procedure).
-- Keeps the description out of the fact table, and gives Power BI a clean DRG slicer.
-- Each code has exactly one description in the source; the unique-key check guards that.
CREATE OR REPLACE TABLE marts.dim_drg AS
WITH drgs AS (
    SELECT DISTINCT
        drg_code,
        drg_description
    FROM staging.stg_inpatient_drg
)
SELECT
    drg_code,
    drg_description
FROM drgs
ORDER BY drg_code;
