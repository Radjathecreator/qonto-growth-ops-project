# Which ad channel brings real customers?

![The pipeline: data from ads, sign-up form, Salesforce, Segment and accounts is cleaned in BigQuery, then becomes three deliverables for Sales, Marketing and Growth Ops](images/pipeline.png)

*Simulated data: CSV files play the role of each tool. This is a personal project, not an official Qonto page.*

## Watch the project in 58 seconds

[![Click to watch the video: from an ad to a customer](images/video.png)](video/from-ad-to-customer.mp4)

## The problems I solve

| Team | Problem | Solution | What I deliver |
|---|---|---|---|
| **Sales** | Some sign-ups never reach Salesforce | Compare sign-ups with Salesforce leads | A list of 49 missing people: 43 to contact, 6 already customers |
| **Marketing** | Ad tools show the cost of a sign-up, not of a customer | Link ad spend to opened accounts | One table with the cost per customer for each channel |
| **Growth Ops** | Tracking errors make the numbers wrong | Find, count and fix each error | Checks that can be run again on new data |

## Main result

**Google brings customers at the lowest cost.** Meta has the cheapest sign-ups, but the most expensive customers.

| Channel | Spend | Sign-ups | Customers | Cost per sign-up | Cost per customer |
|---|---|---|---|---|---|
| Google | €10,105 | 235 | 58 | €43.0 | **€174.2** |
| LinkedIn | €5,939 | 73 | 19 | €81.4 | €312.6 |
| Meta | €9,776 | 462 | 27 | **€21.2** | €362.1 |
| Unknown | – | 60 | 6 | – | – |

## How it works

### 1. Bronze: the raw data

| Tool | What is inside | Rows | File |
|---|---|---|---|
| Meta, Google and LinkedIn Ads | Money spent each day | 273 | [ad_spend](data/ad_spend.csv) |
| Sign-up form | Who signed up on the website | 830 | [signups](data/signups.csv) |
| Salesforce | Who the Sales team knows | 820 | [crm_leads](data/crm_leads.csv) |
| Segment | What visitors do on the website | 3,745 | [web_events](data/web_events.csv) |
| Qonto accounts | Who became a customer | 110 | [accounts](data/accounts.csv) |

[00_load_check](sql/bronze/00_load_check.sql) checks that every file loaded completely.

### 2. Silver: the clean data

| Data | Problem found | What I did | Rows | Query |
|---|---|---|---|---|
| Sign-ups | Channels written in several ways, 60 empty | One name per channel, `unknown` if empty | 830 → 830 | [01_signups](sql/silver/01_signups.sql) |
| Salesforce | 39 people entered twice | Kept the oldest row, which has the real status | 820 → 781 | [02_leads](sql/silver/02_leads.sql) |
| Segment | 34 completed sign-ups recorded twice | Kept the first date | 864 → 830 | [03_events](sql/silver/03_events.sql) |
| Ad spend | None | Nothing to fix | 273 | [04_ad_spend_check](sql/silver/04_ad_spend_check.sql) |
| Accounts | None | Nothing to fix | 110 | [05_accounts_check](sql/silver/05_accounts_check.sql) |

### 3. Gold: the answers

I join the tools with what they have in common:

| Question | How the tables are joined | Query |
|---|---|---|
| What does one customer cost? | Ad spend → *same channel* → Sign-ups → *same company* → Accounts | [06_channel_performance](sql/gold/06_channel_performance.sql) |
| Who is missing from Salesforce? | Sign-ups → *same email* → Salesforce leads | [07_leads_to_send](sql/gold/07_leads_to_send.sql) |

## Limits and next steps

**Limits**
- The data is simulated, so the results do not describe Qonto's real channels.
- It covers three months of ads and 110 customers. LinkedIn has only 19, too few for a big decision.
- 60 sign-ups have no channel, so 6 customers cannot be linked to an ad.

**Next steps, not built yet**
- Replace the CSV files with API connections.
- Send the missing leads to Salesforce automatically.
- Start a welcome email in Braze.

## Run it yourself

1. In BigQuery, create two datasets in the same region (EU): `bronze` and `silver`.
2. Upload each file from [data](data) into `bronze`, one table per file, with the same name and automatic schema detection.
3. Run the SQL files in order, from 00 to 07. Each file says what result to expect.
