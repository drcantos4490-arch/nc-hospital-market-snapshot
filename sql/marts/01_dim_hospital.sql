-- Mart: the hospital dimension, one row per NC hospital (CCN), for Power BI slicers and labels.
-- Combines the CMS hospital list with any hospital found only in the inpatient file
-- (CCN 340073, Duke Health Raleigh), so every fact row has a hospital. Adds UNC Health and region.
CREATE OR REPLACE TABLE marts.dim_hospital AS
WITH inpatient_hospitals AS (
    -- one row per hospital in the inpatient file (each CCN has one name, city and ZIP there)
    SELECT
        ccn,
        MAX(hospital_name)  AS hospital_name,
        MAX(city)           AS city,
        MAX(zip_code)       AS zip_code
    FROM staging.stg_inpatient_drg
    GROUP BY ccn
),

all_hospitals AS (
    -- every CCN from either source; UNION also removes duplicates
    SELECT ccn FROM staging.stg_hospital
    UNION
    SELECT ccn FROM inpatient_hospitals
)

SELECT
    a.ccn,
    -- prefer the current brand name ("Atrium Health Cabarrus") over the legal name
    COALESCE(i.hospital_name, h.hospital_name_cms_list)             AS hospital_name,
    COALESCE(h.city, i.city)                                        AS city,
    h.county,
    COALESCE(h.zip_code, i.zip_code)                                AS zip_code,
    CASE
        WHEN h.county IS NULL THEN 'Unknown'                        -- not in the CMS list, so no county
        ELSE COALESCE(r.region, 'Rest of NC')
    END                                                             AS region,
    COALESCE(h.hospital_type, 'Not in CMS hospital list')           AS hospital_type,
    COALESCE(h.ownership, 'Not in CMS hospital list')               AS ownership,
    h.has_emergency_services,
    h.star_rating,                                                  -- NULL = not rated
    u.ccn IS NOT NULL                                               AS is_unc_health,
    u.relationship                                                  AS unc_relationship,   -- Owned / Managed
    u.joined_year                                                   AS unc_joined_year,
    i.ccn IS NOT NULL                                               AS has_inpatient_data,
    h.ccn IS NOT NULL                                               AS in_cms_hospital_list
FROM all_hospitals AS a
LEFT JOIN staging.stg_hospital             AS h ON h.ccn = a.ccn
LEFT JOIN inpatient_hospitals              AS i ON i.ccn = a.ccn
LEFT JOIN staging.stg_unc_health_hospitals AS u ON u.ccn = a.ccn
LEFT JOIN staging.stg_county_region        AS r ON r.county = h.county
ORDER BY a.ccn;
