-- Check: every fact row points at a real hospital and a real DRG (no orphan records).
-- Returns fact keys missing from a dimension; zero rows = pass.
-- An orphan would show up in Power BI as a "(Blank)" hospital or DRG.
WITH missing_hospital AS (
    SELECT DISTINCT 'ccn not in dim_hospital' AS problem, f.ccn AS missing_key
    FROM marts.fact_inpatient_drg AS f
    LEFT JOIN marts.dim_hospital AS h ON h.ccn = f.ccn
    WHERE h.ccn IS NULL
),

missing_drg AS (
    SELECT DISTINCT 'drg_code not in dim_drg', f.drg_code
    FROM marts.fact_inpatient_drg AS f
    LEFT JOIN marts.dim_drg AS d ON d.drg_code = f.drg_code
    WHERE d.drg_code IS NULL
)

SELECT * FROM missing_hospital
UNION ALL
SELECT * FROM missing_drg;
