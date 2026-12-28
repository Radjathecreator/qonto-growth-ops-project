-- CHANNEL PERFORMANCE: which ad channel brings real customers?
-- Used by: Marketing, to decide where to spend the ad money
-- Result:  4 rows, one per channel


-- Create the gold dataset (only once)
CREATE SCHEMA IF NOT EXISTS gold
OPTIONS (location = 'EU');                  -- same region as bronze and silver


CREATE OR REPLACE TABLE gold.channel_performance AS

-- 1. Total money spent per channel
-- (add it up before joining, or the same euro is counted many times)
WITH costs AS (
  SELECT channel, SUM(spend) AS total_spend
  FROM bronze.ad_spend
  GROUP BY channel
),

-- 2. Sign-ups and customers per channel
customers AS (
  SELECT
    s.channel,
    COUNT(*) AS signups,
    COUNT(a.company_id) AS accounts,        -- only sign-ups that opened an account
    SUM(a.monthly_revenue) AS monthly_revenue
  FROM silver.signups AS s
  LEFT JOIN bronze.accounts AS a            -- keep every sign-up, customer or not
    ON s.company_id = a.company_id
  GROUP BY s.channel
)

-- 3. Put both together and calculate the costs
SELECT
  customers.channel,
  ROUND(total_spend) AS spend,
  signups,
  accounts,
  ROUND(monthly_revenue) AS monthly_revenue,
  ROUND(total_spend / signups, 1) AS cost_per_signup,
  ROUND(total_spend / accounts, 1) AS cost_per_account
FROM customers
LEFT JOIN costs                             -- keep 'unknown', which has no spend
  ON customers.channel = costs.channel;


-- CHECK: look at the result
-- Expected cost per account: google 174.2, linkedin 312.6, meta 362.1
SELECT *
FROM gold.channel_performance
ORDER BY cost_per_account;
