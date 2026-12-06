-- Check: the hand-made seeds match the CMS data (catches typos in seeds/*.csv).
-- Every CCN in the UNC seed must be a real NC hospital, and every county in the
-- region seed must have at least one NC hospital. Zero rows = pass.
WITH unknown_ccns AS (
    SELECT 'UNC seed ccn not found in CMS data' AS problem, u.ccn AS value, u.hospital_name AS seed_name
    FROM staging.stg_unc_health_hospitals AS u
    LEFT JOIN marts.dim_hospital AS h ON h.ccn = u.ccn
    WHERE h.ccn IS NULL
),

unknown_counties AS (
    SELECT 'region seed county has no NC hospital', r.county, r.region
    FROM staging.stg_county_region AS r
    WHERE r.county NOT IN (SELECT county FROM marts.dim_hospital WHERE county IS NOT NULL)
)

SELECT * FROM unknown_ccns
UNION ALL
SELECT * FROM unknown_counties;
