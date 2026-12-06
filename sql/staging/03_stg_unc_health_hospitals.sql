-- Staging: one row per UNC Health hospital (CCN), from the hand-made seed seeds/unc_health_hospitals.csv.
-- relationship follows UNC Health's audited annual report: Owned (in its financial statements)
-- or Managed (separate entity under a management services agreement). joined_year = year that took effect.
CREATE OR REPLACE VIEW staging.stg_unc_health_hospitals AS
WITH source AS (
    SELECT *
    FROM raw.unc_health_hospitals
)
SELECT
    TRIM(ccn)                         AS ccn,
    TRIM(hospital_name)               AS hospital_name,  -- for readability only; joins use ccn
    TRIM(relationship)                AS relationship,   -- Owned / Managed
    CAST(TRIM(joined_year) AS INTEGER) AS joined_year    -- a typo like "20l6" fails loudly here
FROM source;
