-- Staging: one row per hospital x DRG from the CMS Medicare inpatient file (data year 2024).
-- Renames columns and casts counts to INTEGER and dollars to DECIMAL (exact cents).
-- Also computes total Medicare payment, so Power BI can build a weighted average later.
CREATE OR REPLACE VIEW staging.stg_inpatient_drg AS
WITH source AS (
    SELECT *
    FROM raw.inpatient_provider_drg_2024
)
SELECT
    TRIM(Rndrng_Prvdr_CCN)                           AS ccn,
    TRIM(Rndrng_Prvdr_Org_Name)                      AS hospital_name,  -- current brand name
    UPPER(TRIM(Rndrng_Prvdr_City))                   AS city,
    TRIM(Rndrng_Prvdr_Zip5)                          AS zip_code,
    TRIM(DRG_Cd)                                     AS drg_code,       -- text: keeps "023"
    TRIM(DRG_Desc)                                   AS drg_description,
    CAST(Tot_Dschrgs AS INTEGER)                     AS total_discharges,
    CAST(Avg_Submtd_Cvrd_Chrg AS DECIMAL(12, 2))     AS avg_submitted_charge,
    CAST(Avg_Tot_Pymt_Amt AS DECIMAL(12, 2))         AS avg_total_payment,
    CAST(Avg_Mdcr_Pymt_Amt AS DECIMAL(12, 2))        AS avg_medicare_payment,
    -- discharges x average payment = total paid. Multiplied before rounding to cents,
    -- so the rounding of the average isn't multiplied by the discharge count.
    CAST(CAST(Tot_Dschrgs AS INTEGER) * CAST(Avg_Mdcr_Pymt_Amt AS DOUBLE)
         AS DECIMAL(14, 2))                          AS total_medicare_payment
FROM source;
