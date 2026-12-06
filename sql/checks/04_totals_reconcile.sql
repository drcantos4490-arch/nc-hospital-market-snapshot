-- Check: total discharges and total Medicare payments in the fact match the raw data.
-- Row counts can match while numbers don't (for example, a bad cast); this compares the sums.
-- Zero rows = pass. Payments may differ by up to $1 in total from rounding to cents.
WITH raw_totals AS (
    SELECT
        SUM(CAST(Tot_Dschrgs AS INTEGER))                                       AS discharges,
        SUM(CAST(Tot_Dschrgs AS INTEGER) * CAST(Avg_Mdcr_Pymt_Amt AS DOUBLE))   AS medicare_payment
    FROM raw.inpatient_provider_drg_2024
),

fact_totals AS (
    SELECT
        SUM(total_discharges)        AS discharges,
        SUM(total_medicare_payment)  AS medicare_payment
    FROM marts.fact_inpatient_drg
)

SELECT
    r.discharges        AS raw_discharges,
    f.discharges        AS fact_discharges,
    r.medicare_payment  AS raw_medicare_payment,
    f.medicare_payment  AS fact_medicare_payment
FROM raw_totals AS r
CROSS JOIN fact_totals AS f
WHERE r.discharges <> f.discharges
   OR ABS(r.medicare_payment - f.medicare_payment) > 1;
