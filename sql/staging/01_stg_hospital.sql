-- Staging: one row per NC hospital from the CMS Hospital General Information list.
-- Renames the CMS columns to readable names and casts the star rating to a number.
-- "Not Available" becomes NULL; any other non-number makes the cast fail loudly on purpose.
CREATE OR REPLACE VIEW staging.stg_hospital AS
WITH source AS (
    SELECT *
    FROM raw.hospital_general_info
)
SELECT
    TRIM(facility_id)                 AS ccn,
    TRIM(facility_name)               AS hospital_name_cms_list,  -- legal name, in capitals
    TRIM(citytown)                    AS city,
    UPPER(TRIM(countyparish))         AS county,
    TRIM(zip_code)                    AS zip_code,
    hospital_type,
    hospital_ownership                AS ownership,
    emergency_services = 'Yes'        AS has_emergency_services,
    CASE
        WHEN hospital_overall_rating = 'Not Available' THEN NULL
        ELSE CAST(hospital_overall_rating AS INTEGER)
    END                               AS star_rating
FROM source;
