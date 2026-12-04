-- Check: values are in their allowed ranges.
-- Star ratings 1-5 (or NULL), discharges at least 11 (CMS hides smaller counts),
-- no negative payments, and UNC relationship is Owned / Managed / Affiliated. Zero rows = pass.
WITH bad_ratings AS (
    SELECT 'star_rating not 1-5' AS problem, ccn AS key, CAST(star_rating AS VARCHAR) AS value
    FROM marts.dim_hospital
    WHERE star_rating NOT BETWEEN 1 AND 5
),

bad_discharges AS (
    SELECT 'total_discharges below 11', ccn || ' / ' || drg_code, CAST(total_discharges AS VARCHAR)
    FROM marts.fact_inpatient_drg
    WHERE total_discharges < 11
),

bad_payments AS (
    SELECT 'negative payment', ccn || ' / ' || drg_code, CAST(avg_medicare_payment AS VARCHAR)
    FROM marts.fact_inpatient_drg
    WHERE avg_medicare_payment < 0 OR avg_total_payment < 0 OR avg_submitted_charge < 0
),

bad_relationships AS (
    SELECT 'unc_relationship not Owned/Managed/Affiliated', ccn, COALESCE(relationship, '(blank)')
    FROM staging.stg_unc_health_hospitals
    WHERE relationship IS NULL OR relationship NOT IN ('Owned', 'Managed', 'Affiliated')
),

bad_regions AS (
    SELECT 'region blank in county_region seed', county, '(blank)'
    FROM staging.stg_county_region
    WHERE region IS NULL OR region = ''
)

SELECT * FROM bad_ratings
UNION ALL SELECT * FROM bad_discharges
UNION ALL SELECT * FROM bad_payments
UNION ALL SELECT * FROM bad_relationships
UNION ALL SELECT * FROM bad_regions;
