# Which ad channel brings real customers?

![The pipeline: data from ads, sign-up form, Salesforce, Segment and accounts is cleaned in BigQuery, then becomes three deliverables for Sales, Marketing and Growth Ops](images/pipeline.png)

*Simulated data: CSV files play the role of each tool. This is a personal project, not an official Qonto page.*

A small BigQuery project that follows people from the ad to the opened account.
It answers two questions:

1. Which ad channel brings real customers, not only sign-ups?
2. Which sign-ups never reached the Sales team?

## Results

**1. Google brings customers at the lowest cost.** Meta has the cheapest sign-ups, but the most expensive customers.

| Channel | Spend | Sign-ups | Customers | Cost per sign-up | Cost per customer |
|---|---|---|---|---|---|
| Google | €10,105 | 235 | 58 | €43.0 | **€174.2** |
| LinkedIn | €5,939 | 73 | 19 | €81.4 | €312.6 |
| Meta | €9,776 | 462 | 27 | **€21.2** | €362.1 |
| Unknown | – | 60 | 6 | – | – |

**2. 49 sign-ups never reached the Sales team.** 6 of them are already customers, so Sales has 43 people to contact.

## How it works

| Step | What happens | Status |
|---|---|---|
| Bronze | Load the raw files, without changing them | Done |
| Silver | Find and fix the errors | Done |
| Gold | Answer the two questions | Done |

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

## Gold: the answers

| Table | Used by | What it answers | Rows | Query |
|---|---|---|---|---|
| `channel_performance` | Marketing | Where should we spend the ad money? | 4 | [06_channel_performance](sql/gold/06_channel_performance.sql) |
| `leads_to_send` | Sales | Who should we contact? | 49 | [07_leads_to_send](sql/gold/07_leads_to_send.sql) |

## How to run it

Run the files in order, from 00 to 07.
Each file explains what it does and the result to expect.

## About the data

The data is simulated: it does not contain real customers.
In a real company, each file would be replaced by a connection to the tool.
