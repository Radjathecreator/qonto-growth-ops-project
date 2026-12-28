# Which ad channel brings real customers?

A small BigQuery project that follows people from the ad to the opened account.
It answers two questions:

1. Which ad channel brings real customers, not only sign-ups?
2. Which sign-ups never reached the Sales team?

**Status:** data loaded and cleaned. The final results (gold) come next.

## How it works

| Step | What happens | Status |
|---|---|---|
| Bronze | Load the raw files, without changing them | Done |
| Silver | Find and fix the errors | Done |
| Gold | Answer the two questions | Next |

## Bronze: the raw data

| Table | What it contains | Rows |
|---|---|---|
| `ad_spend` | Money spent on Meta, Google and LinkedIn ads each day | 273 |
| `signups` | People who signed up on the website | 830 |
| `web_events` | What visitors do on the website | 3,745 |
| `crm_leads` | People in the Sales tool | 820 |
| `accounts` | Customers who opened an account | 110 |

Query: [00_load_check](sql/bronze/00_load_check.sql) checks that every file loaded completely.

## Silver: what I checked and fixed

| Data | Problem found | What I did | Rows before → after | Query |
|---|---|---|---|---|
| Sign-ups | Channels written in several ways, 60 with no channel | One name per channel, `unknown` if empty | 830 → 830 | [01_signups](sql/silver/01_signups.sql) |
| Sales leads | 39 people entered twice | Kept the oldest row | 820 → 781 | [02_leads](sql/silver/02_leads.sql) |
| Completed sign-up events | 34 recorded twice | Kept the first date | 864 → 830 | [03_events](sql/silver/03_events.sql) |
| Ad spend | None | Nothing to fix | 273 | [04_ad_spend_check](sql/silver/04_ad_spend_check.sql) |
| Accounts | None | Nothing to fix | 110 | [05_accounts_check](sql/silver/05_accounts_check.sql) |

Each file explains the problem, the solution and the expected result.
Run them in order, from 00 to 05.

## About the data

The data is simulated: it does not contain real customers.
In a real company, each file would be replaced by a connection to the tool.
