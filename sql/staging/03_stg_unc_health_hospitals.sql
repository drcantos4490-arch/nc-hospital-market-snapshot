-- Staging: one row per UNC Health hospital, from the hand-made seed seeds/unc_health_hospitals.csv.
-- Counts owned, managed and affiliated hospitals (David's definition); `relationship` says which.
-- Only trims spaces; the join to the CMS data is on ccn.
CREATE OR REPLACE VIEW staging.stg_unc_health_hospitals AS
WITH source AS (
    SELECT *
    FROM raw.unc_health_hospitals
)
SELECT
    TRIM(ccn)            AS ccn,
    TRIM(hospital_name)  AS hospital_name,
    TRIM(relationship)   AS relationship   -- Owned / Managed / Affiliated
FROM source;
