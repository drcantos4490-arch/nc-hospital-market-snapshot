-- Staging: one row per county that belongs to a named region, from seeds/county_region.csv.
-- County names are uppercased to match how CMS writes them (MECKLENBURG, MC DOWELL).
-- Counties not in this list become "Rest of NC" in dim_hospital.
CREATE OR REPLACE VIEW staging.stg_county_region AS
WITH source AS (
    SELECT *
    FROM raw.county_region
)
SELECT
    UPPER(TRIM(county))  AS county,
    TRIM(region)         AS region
FROM source;
