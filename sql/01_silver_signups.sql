-- silver.signups: one row per sign-up, with clean channel names
-- Source: bronze.signups (simulated CSV export, 830 rows)
-- Cleaning:
--   1. Group channel names: facebook = meta, google_ads = google
--   2. Ignore capital letters: Meta = meta
--   3. Keep the 60 sign-ups with no channel (NULL) as 'unknown', to keep the total correct
-- Check: 830 rows in, 830 rows out

CREATE OR REPLACE TABLE silver.signups AS
SELECT
  signup_id,
  email,
  company_id,
  CASE
    WHEN LOWER(channel) IN ('meta', 'facebook') THEN 'meta'
    WHEN LOWER(channel) IN ('google', 'google_ads') THEN 'google'
    WHEN LOWER(channel) = 'linkedin' THEN 'linkedin'
    ELSE 'unknown'
  END AS channel,
  created_at
FROM bronze.signups;
