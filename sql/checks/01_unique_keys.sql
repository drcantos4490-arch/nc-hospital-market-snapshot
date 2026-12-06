-- Check: each table's key is unique (one row per hospital, per DRG, per hospital x DRG),
-- and so is each hospital's display name. Returns the duplicates; zero rows = pass. A duplicate key
-- double-counts discharges; a duplicate name merges two hospitals into one bar in Power BI.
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

hospital_name_dupes AS (
    -- Power BI groups visuals by name, not CCN (found: two different hospitals both named "Wakemed")
    SELECT 'dim_hospital name', hospital_name, COUNT(*)
    FROM marts.dim_hospital
    GROUP BY hospital_name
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
SELECT * FROM hospital_name_dupes
UNION ALL
SELECT * FROM fact_dupes;
