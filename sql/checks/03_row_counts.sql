-- Check: each mart has as many rows as its source says it should.
-- Compares mart row counts with counts taken straight from the raw tables; zero rows = pass.
-- Catches rows lost or multiplied by a join (today: 122 hospitals, 354 DRGs, 4,459 facts).
WITH counts AS (
    SELECT
        'dim_hospital' AS table_name,
        (SELECT COUNT(*) FROM marts.dim_hospital) AS mart_rows,
        -- every distinct CCN in either raw source
        (SELECT COUNT(*) FROM (
            SELECT TRIM(facility_id) FROM raw.hospital_general_info
            UNION
            SELECT TRIM(Rndrng_Prvdr_CCN) FROM raw.inpatient_provider_drg_2024
        )) AS expected_rows

    UNION ALL
    SELECT
        'dim_drg',
        (SELECT COUNT(*) FROM marts.dim_drg),
        (SELECT COUNT(DISTINCT TRIM(DRG_Cd)) FROM raw.inpatient_provider_drg_2024)

    UNION ALL
    SELECT
        'fact_inpatient_drg',
        (SELECT COUNT(*) FROM marts.fact_inpatient_drg),
        (SELECT COUNT(*) FROM raw.inpatient_provider_drg_2024)
)
SELECT *
FROM counts
WHERE mart_rows <> expected_rows;
