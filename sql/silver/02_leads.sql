-- LEADS: people in the Sales tool (CRM)
-- Problem:  39 people were entered twice
-- Solution: clean the email, then keep the oldest row per person
--           (the newer copy always says 'new' and hides the real status)
-- Result:   820 rows in, 781 rows out


-- CHECK: which emails appear more than once?
-- Expected: 39 lines
SELECT
  LOWER(TRIM(email)) AS email_clean,
  COUNT(*) AS nb
FROM bronze.crm_leads
GROUP BY email_clean
HAVING COUNT(*) > 1;


-- CLEAN
CREATE OR REPLACE TABLE silver.leads AS
WITH ranked AS (
  SELECT
    lead_id,
    LOWER(TRIM(email)) AS email,          -- lowercase, no extra spaces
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
