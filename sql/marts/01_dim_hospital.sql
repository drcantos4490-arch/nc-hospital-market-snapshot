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
),

county_overrides AS (
    -- hospitals missing from the CMS list have no county there, so we fill it in by hand.
    -- 340073 Duke Health Raleigh Hospital is in Raleigh, Wake County.
    SELECT *
    FROM (VALUES ('340073', 'WAKE')) AS t(ccn, county)
),

hospital_county AS (
    -- one county per hospital: the CMS list first, the override if the list has none
    SELECT
        a.ccn,
        COALESCE(h.county, o.county) AS county
    FROM all_hospitals AS a
    LEFT JOIN staging.stg_hospital AS h ON h.ccn = a.ccn
    LEFT JOIN county_overrides     AS o ON o.ccn = a.ccn
),

hospital_names AS (
    -- prefer the current brand name ("Atrium Health Cabarrus") over the legal name
    SELECT
        a.ccn,
        COALESCE(i.hospital_name, h.hospital_name_cms_list) AS base_name,
        COALESCE(h.city, i.city)                            AS city
    FROM all_hospitals AS a
    LEFT JOIN staging.stg_hospital AS h ON h.ccn = a.ccn
    LEFT JOIN inpatient_hospitals  AS i ON i.ccn = a.ccn
),

display_names AS (
    -- Power BI groups by name, so names must be unique. WakeMed Raleigh and WakeMed Cary are
    -- both "Wakemed" in the CMS file; when a name repeats, add the city: "Wakemed (Raleigh)".
    -- The city is title-cased by hand (DuckDB has no INITCAP); fine for one-word cities.
    SELECT
        ccn,
        CASE
            WHEN COUNT(*) OVER (PARTITION BY base_name) > 1
                THEN base_name || ' (' || UPPER(LEFT(city, 1)) || LOWER(SUBSTR(city, 2)) || ')'
            ELSE base_name
        END AS hospital_name
    FROM hospital_names
)

SELECT
    a.ccn,
    n.hospital_name,                                                -- unique display name (see display_names)
    COALESCE(h.city, i.city)                                        AS city,
    c.county,
    COALESCE(h.zip_code, i.zip_code)                                AS zip_code,
    CASE
        WHEN c.county IS NULL THEN 'Unknown'                        -- no county from any source
        ELSE COALESCE(r.region, 'Rest of NC')
    END                                                             AS region,
    COALESCE(h.hospital_type, 'Not in CMS hospital list')           AS hospital_type,
    COALESCE(h.ownership, 'Not in CMS hospital list')               AS ownership,
    h.has_emergency_services,
    h.star_rating,                                                  -- NULL = not rated
    u.ccn IS NOT NULL                                               AS is_unc_health,
    -- same flag as text, so a Power BI slicer shows "UNC Health" / "Other" instead of True / False
    CASE WHEN u.ccn IS NOT NULL THEN 'UNC Health' ELSE 'Other' END  AS health_system_group,
    u.relationship                                                  AS unc_relationship,   -- Owned / Managed
    u.joined_year                                                   AS unc_joined_year,
    i.ccn IS NOT NULL                                               AS has_inpatient_data,
    h.ccn IS NOT NULL                                               AS in_cms_hospital_list
FROM all_hospitals AS a
LEFT JOIN staging.stg_hospital             AS h ON h.ccn = a.ccn
LEFT JOIN inpatient_hospitals              AS i ON i.ccn = a.ccn
LEFT JOIN hospital_county                  AS c ON c.ccn = a.ccn
LEFT JOIN display_names                    AS n ON n.ccn = a.ccn
LEFT JOIN staging.stg_unc_health_hospitals AS u ON u.ccn = a.ccn
LEFT JOIN staging.stg_county_region        AS r ON r.county = c.county
ORDER BY a.ccn;
