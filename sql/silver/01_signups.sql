-- SIGN-UPS: people who signed up on the website
-- Problem:  the same channel has several names, and 60 sign-ups have no channel
-- Solution: use one name per channel, and 'unknown' when it is empty
-- Result:   830 rows in, 830 rows out


-- CHECK: how is each channel written?
-- Expected: 9 lines (meta, Meta, facebook, google, Google, google_ads...)
SELECT channel, COUNT(*) AS nb
FROM bronze.signups
GROUP BY channel
ORDER BY nb DESC;


-- CLEAN
CREATE OR REPLACE TABLE silver.signups AS
SELECT
  signup_id,
  email,
  company_id,
  CASE
    WHEN LOWER(channel) IN ('meta', 'facebook') THEN 'meta'
    WHEN LOWER(channel) IN ('google', 'google_ads') THEN 'google'
    WHEN LOWER(channel) = 'linkedin' THEN 'linkedin'
    ELSE 'unknown'                        -- no channel
  END AS channel,
  created_at
FROM bronze.signups;
