-- Check: no key column is NULL or empty.
-- Returns one row per table that has a missing key; zero rows = pass.
-- A missing key can't join to anything, so its numbers would fall out of the report.
WITH missing_keys AS (
    SELECT 'dim_hospital.ccn' AS key_column, COUNT(*) AS missing_count
    FROM marts.dim_hospital
    WHERE ccn IS NULL OR ccn = ''

    UNION ALL
    SELECT 'dim_drg.drg_code', COUNT(*)
    FROM marts.dim_drg
    WHERE drg_code IS NULL OR drg_code = ''

    UNION ALL
    SELECT 'fact_inpatient_drg.ccn / drg_code', COUNT(*)
    FROM marts.fact_inpatient_drg
    WHERE ccn IS NULL OR ccn = '' OR drg_code IS NULL OR drg_code = ''
)
SELECT *
FROM missing_keys
WHERE missing_count > 0;
