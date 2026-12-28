-- ACCOUNTS: customers who opened an account
-- Problem:  none
-- Result:   110 rows, already clean, so no silver table is needed


-- CHECK 1: is anything duplicated, missing or strange?
-- Expected: 110 rows, 110 companies, 0 missing
SELECT
  COUNT(*) AS nb_rows,
  COUNT(DISTINCT company_id) AS nb_companies, -- same as nb_rows = no duplicates
  COUNTIF(opened_at IS NULL) AS missing_date,
  COUNTIF(monthly_revenue IS NULL) AS missing_revenue,
  MIN(opened_at) AS first_day,
  MAX(opened_at) AS last_day,
  MIN(monthly_revenue) AS lowest_revenue,
  MAX(monthly_revenue) AS highest_revenue
FROM bronze.accounts;


-- CHECK 2: which accounts have no sign-up?
-- Expected: no rows
SELECT a.company_id
FROM bronze.accounts AS a
LEFT JOIN silver.signups AS s
  ON a.company_id = s.company_id
WHERE s.company_id IS NULL;                   -- no matching sign-up found
