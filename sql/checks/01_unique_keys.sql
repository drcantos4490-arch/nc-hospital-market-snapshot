-- Check: each table's key is unique (one row per hospital, per DRG, per hospital x DRG).
-- Returns the duplicated keys; zero rows = pass. A duplicate would double-count discharges
-- in Power BI (for example, a CCN typed twice in the UNC seed would duplicate a hospital).
WITH dim_hospital_dupes AS (
    SELECT 'dim_hospital' AS table_name, ccn AS duplicated_key, COUNT(*) AS row_count
    FROM marts.dim_hospital
    GROUP BY ccn
    HAVING COUNT(*) > 1
),

dim_drg_dupes AS (
    SELECT 'dim_drg', drg_code, COUNT(*)
    FROM marts.dim_drg
    GROUP BY drg_code
    HAVING COUNT(*) > 1
),

fact_dupes AS (
    SELECT 'fact_inpatient_drg', ccn || ' / ' || drg_code, COUNT(*)
    FROM marts.fact_inpatient_drg
    GROUP BY ccn, drg_code
    HAVING COUNT(*) > 1
)

SELECT * FROM dim_hospital_dupes
UNION ALL
SELECT * FROM dim_drg_dupes
UNION ALL
SELECT * FROM fact_dupes;
