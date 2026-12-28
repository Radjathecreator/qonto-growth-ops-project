SELECT
  LOWER(TRIM(email)) AS email_clean,
  COUNT(*) AS nb
FROM bronze.crm_leads
GROUP BY email_clean
HAVING COUNT(*) > 1      -- only emails that appear more than once
ORDER BY nb DESC;

-- silver.leads: one row per person, with a clean email
-- Source: bronze.crm_leads (simulated CSV export, 820 rows)
-- Cleaning:
--   1. Email in lowercase, without extra spaces
--   2. Keep the oldest row per email: the later copy is always 'new',
--      so keeping it would lose the real status (customer, lost...)
-- Check: 820 rows in, 781 rows out (39 duplicates removed)

CREATE OR REPLACE TABLE silver.leads AS

WITH ranked AS (
  SELECT
    lead_id,
    LOWER(TRIM(email)) AS email,          -- clean the email
    status,
    created_at,
    ROW_NUMBER() OVER (
      PARTITION BY LOWER(TRIM(email))     -- one group per person
      ORDER BY created_at                 -- oldest row gets number 1
    ) AS rn
  FROM bronze.crm_leads
)
SELECT lead_id, email, status, created_at
FROM ranked
WHERE rn = 1;                             -- keep only the oldest row
