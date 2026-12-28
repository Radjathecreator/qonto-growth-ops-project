-- EVENTS: what visitors do on the website
-- Problem:  34 sign-ups were recorded twice, and some have no channel
-- Solution: keep one row per sign-up, with its first date
-- Result:   864 completed sign-ups in, 830 rows out


-- CHECK 1: is anything missing?
-- Expected: signup_id is only filled for signup_completed (this is normal)
--           62 completed sign-ups have no channel
SELECT
  event_name,
  COUNT(*) AS nb_rows,
  COUNTIF(signup_id IS NULL) AS missing_signup_id,
  COUNTIF(utm_source IS NULL) AS missing_channel
FROM bronze.web_events
GROUP BY event_name;


-- CHECK 2: how is each channel written?
-- Expected: one name per channel, plus 182 empty rows
SELECT utm_source, COUNT(*) AS nb_rows
FROM bronze.web_events
GROUP BY utm_source;


-- CHECK 3: which sign-ups were recorded more than once?
-- Expected: 34 lines
SELECT signup_id, COUNT(*) AS nb
FROM bronze.web_events
WHERE event_name = 'signup_completed'
GROUP BY signup_id
HAVING COUNT(*) > 1;


-- CLEAN
CREATE OR REPLACE TABLE silver.events AS
SELECT
  signup_id,
  IFNULL(utm_source, 'unknown') AS channel,   -- no channel = unknown
  MIN(event_time) AS signup_time              -- keep the first date
FROM bronze.web_events
WHERE event_name = 'signup_completed'
GROUP BY signup_id, channel;
