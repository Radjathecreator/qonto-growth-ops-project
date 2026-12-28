SELECT 
  channel,
  COUNT(*) as nb 
FROM `bronze.signups` 
GROUP BY channel
ORDER BY nb DESC;

CREATE OR REPLACE TABLE silver.signups AS
SELECT
  signup_id, 
  email, 
  company_id, 
  CASE
    WHEN LOWER(channel) IN ('meta', 'facebook') THEN 'meta'
    WHEN LOWER(channel) IN ('google', 'Google', 'google_ads') THEN 'google'
    WHEN LOWER(channel) = 'linkedin' THEN 'linkedin'
    ELSE 'unknown'
  END AS channel,
  created_at
FROM `qonto-growth-project`.bronze.signups;
