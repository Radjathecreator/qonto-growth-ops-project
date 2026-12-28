-- AD SPEND: money spent on ads each day
-- Problem:  none
-- Result:   273 rows, already clean, so no silver table is needed


-- CHECK 1: is anything duplicated, missing or strange?
-- Expected: 3 lines, 91 rows and 91 days each, 0 missing
SELECT
  channel,
  COUNT(*) AS nb_rows,
  COUNT(DISTINCT date) AS nb_days,            -- same as nb_rows = no duplicates
  COUNTIF(spend IS NULL) AS missing_spend,
  MIN(spend) AS lowest,
  MAX(spend) AS highest
FROM bronze.ad_spend
GROUP BY channel;


-- CHECK 2: is any day missing?
-- Expected: expected_days = real_days = 91
SELECT
  channel,
  MIN(date) AS first_day,
  MAX(date) AS last_day,
  DATE_DIFF(MAX(date), MIN(date), DAY) + 1 AS expected_days,
  COUNT(DISTINCT date) AS real_days
FROM bronze.ad_spend
GROUP BY channel;
