-- BRONZE: the raw files, loaded without any change
-- How: each CSV file was uploaded in the BigQuery console, one table per file
-- Why: we always keep the original data, so we can go back to it


-- CHECK: did every file load completely?
-- Expected: ad_spend 273, signups 830, web_events 3745, crm_leads 820, accounts 110
SELECT 'ad_spend' AS table_name, COUNT(*) AS nb_rows FROM bronze.ad_spend
UNION ALL
SELECT 'signups', COUNT(*) FROM bronze.signups
UNION ALL
SELECT 'web_events', COUNT(*) FROM bronze.web_events
UNION ALL
SELECT 'crm_leads', COUNT(*) FROM bronze.crm_leads
UNION ALL
SELECT 'accounts', COUNT(*) FROM bronze.accounts;
