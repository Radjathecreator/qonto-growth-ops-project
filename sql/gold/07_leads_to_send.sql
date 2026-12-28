-- LEADS TO SEND: which sign-ups never reached Sales?
-- Used by: Sales, to know who to contact
-- Result:  49 rows, one per person missing from the Sales tool


CREATE OR REPLACE TABLE gold.leads_to_send AS
SELECT
  s.signup_id,
  s.email,
  s.company_id,
  s.channel,
  s.created_at
FROM silver.signups AS s
LEFT JOIN silver.leads AS l     -- keep every sign-up, found in Sales or not
  ON s.email = l.email
WHERE l.email IS NULL;          -- keep only those not found in Sales


-- CHECK 1: how many people per channel?
-- Expected: meta 26, google 15, linkedin 6, unknown 2 (total 49)
SELECT channel, COUNT(*) AS nb
FROM gold.leads_to_send
GROUP BY channel
ORDER BY nb DESC;


-- CHECK 2: who is already a customer?
-- Expected: 6 rows (Sales should not contact them as new prospects)
SELECT l.email, l.channel, a.opened_at
FROM gold.leads_to_send AS l
JOIN bronze.accounts AS a
  ON l.company_id = a.company_id;
