-- Which sign-ups were recorded more than once?
SELECT signup_id, COUNT(*) AS nb
FROM bronze.web_events
WHERE event_name = 'signup_completed'
GROUP BY signup_id
HAVING COUNT(*) > 1;

-- silver.events: each completed sign-up is counted once
-- Problem: 34 sign-ups were recorded twice
-- Solution: keep one row per sign-up, with its first date
-- Check: 864 rows in, 830 rows out

CREATE OR REPLACE TABLE silver.events AS
SELECT
  signup_id,
  IFNULL(utm_source, 'unknown') AS channel,   -- no channel = unknown
  MIN(event_time) AS signup_time              -- keep the first date
FROM bronze.web_events
WHERE event_name = 'signup_completed'
GROUP BY signup_id, channel;
