# 🧭 From Ad to Customer

People click on an ad, sign up, and become customers. Some of them get lost on the way. I built this project to find them, and to see which ads really bring customers.



https://github.com/user-attachments/assets/eafb2880-3f2d-426b-888b-0067d8a84928

*🎬 The player doesn't work? [Watch it on YouTube](https://youtu.be/viP95-oF_VE).*

*All the data is simulated. This is a personal project, not affiliated with Qonto.*

**👋 Recruiter?** Read [In Short](#-in-short) and [What It Delivers](#-what-it-delivers): it takes one minute.<br>
**🛠️ Technical?** Go to [The Process](#-the-process) and [Technical Choices](#-technical-choices).

## 👋 In Short

- **The problem**: Marketing, Sales and the website use different tools. When the tools don't match, people get lost and the numbers are wrong.
- **What I did**: I put the data from five sources in one place, fixed the errors, and compared the sources.
- **What I found**: 49 people signed up, but Sales never received them. And the ads with the cheapest sign-ups were not the ones with the cheapest customers.

## 🦄 What It Delivers

Here's what each team gets:

- **Sales**: A list of **49 missing people**. 43 are ready to contact, and 6 are already customers.

- **Marketing**: The real cost of a **customer** for each ad channel, not only the cost of a sign-up.

- **Growth Ops**: Checks that find errors in the data, and can be run again when new data arrives.

### 🎯 The Main Result

**Meta brings the cheapest sign-ups, but Google brings the cheapest customers.**

| Channel | Spend | Sign-ups | Customers | Cost per sign-up | Cost per customer |
|---|---|---|---|---|---|
| Google | €10,105 | 235 | 58 | €43.0 | **€174.2** |
| LinkedIn | €5,939 | 73 | 19 | €81.4 | €312.6 |
| Meta | €9,776 | 462 | 27 | **€21.2** | €362.1 |
| Unknown | – | 60 | 6 | – | – |

Google and Meta had a similar budget, but Google brought twice as many customers.

## 📦 Technologies

- `BigQuery`: stores the data and runs the queries
- `SQL`: checks, cleans and joins the data
- `Python`: asks a public API for company details
- `CSV` files: play the role of `Meta Ads`, `Google Ads`, `LinkedIn Ads`, `Segment` and `Salesforce`

## 🧑‍🍳 The Process

![The pipeline: data from the tools is cleaned in BigQuery, then becomes three deliverables](images/pipeline.png)

I worked in three steps: load the raw data (bronze), clean it (silver), and answer the questions (gold).

### 🥉 Bronze: Load the Data

The original files, never changed, so I can always go back to them. A [load check](sql/bronze/00_load_check.sql) counts the rows of each table.

| Source | What is inside | Table | Rows |
|---|---|---|---|
| Meta, Google and LinkedIn Ads | Money spent each day | [`ad_spend`](data/ad_spend.csv) | 273 |
| Sign-up form | Who signed up | [`signups`](data/signups.csv) | 830 |
| Salesforce | Who the Sales team knows | [`crm_leads`](data/crm_leads.csv) | 820 |
| Segment | What visitors do on the website | [`web_events`](data/web_events.csv) | 3,745 |
| Customer accounts | Who became a customer | [`accounts`](data/accounts.csv) | 110 |

### 🥈 Silver: Clean the Data

I looked for problems first, then fixed only what was broken.

| Data | Problem | Fix | Rows | Query |
|---|---|---|---|---|
| Sign-ups | Channel written in several ways, 60 empty | One name per channel, `unknown` if empty | 830 → 830 | [01](sql/silver/01_signups.sql) |
| Salesforce | 39 people entered twice | Keep the oldest row | 820 → 781 | [02](sql/silver/02_leads.sql) |
| Segment | 34 sign-ups recorded twice | Keep the first date | 864 → 830 | [03](sql/silver/03_events.sql) |
| Ad spend | None | Nothing to fix | 273 | [04](sql/silver/04_ad_spend_check.sql) |
| Accounts | None | Nothing to fix | 110 | [05](sql/silver/05_accounts_check.sql) |

### 🥇 Gold: Answer the Questions

| Question | How I join the data | Query |
|---|---|---|
| What does one customer cost? | Ad spend → *channel* → Sign-ups → *company_id* → Accounts | [06](sql/gold/06_channel_performance.sql) |
| Who is missing from Salesforce? | Sign-ups → *email* → Salesforce leads | [07](sql/gold/07_leads_to_send.sql) |

This is the query that finds the 49 missing people:

```sql
SELECT s.signup_id, s.email, s.company_id, s.channel, s.created_at
FROM silver.signups AS s
LEFT JOIN silver.leads AS l     -- keep every sign-up, found in Sales or not
  ON s.email = l.email
WHERE l.email IS NULL;          -- keep only those not found in Sales
```

### 🐍 Python: Add Company Details

A name alone is not enough to prepare a sales call. This [Python file](python/company_details.py) asks the free French company API for more details:

```python
answer = requests.get(url, params={"q": "Le Petit Fleuriste Bordeaux"})
```

| Business | City | Team | Locations | Open since |
|---|---|---|---|---|
| Florist | Bordeaux | 3 to 5 people | 2 | 2014 |

*This is a separate test with a real company, because the companies in my data are invented.*

## 🧠 Technical Choices

- **Keep the oldest lead, not the newest**: The second copy always says `new`, so it hides the real status. I use `ROW_NUMBER()` to number the rows of each person, and keep the first.

- **Clean emails before joining**: `LOWER(TRIM(email))` removes capital letters and extra spaces. Without it, the same person can look like two different people.

- **Add up the ad spend before joining**: Joining daily spend directly to sign-ups would count the same euro many times.

- **Keep `unknown` as a channel**: Removing the 60 sign-ups without a channel would also hide 6 real customers.

- **Write the expected result in each query**: For example, `Expected: 39 lines`. If the result is different, something changed in the data.

- **Never take the first API result blindly**: "Le Petit Fleuriste" alone gives more than 30 companies. I keep the result only when there is exactly one, so Sales does not call the wrong company.

## 📚 What I Learned

- **Check before cleaning**: Two tables had no errors at all. Looking first stopped me from changing data that was already right.
- **Choosing is harder than deleting**: Removing duplicates is easy. Knowing which row to keep means understanding how Sales uses the data.
- **A number needs a team**: "49 missing" is only a number. "43 people to contact" is something Sales can use.

## 💭 How can it be improved?

- Replace the CSV files with API connections.
- Connect the Python file to the leads list, to add company details to each lead.
- Send the missing leads to Salesforce automatically.
- Send a welcome email with Braze.
- Use more data: 19 LinkedIn customers are too few for a big decision.

## 🚦 Running the Project

1. In BigQuery, create two datasets in the same region (EU): `bronze` and `silver`.
2. Upload each file from [data](data) into `bronze`, one table per file, with the same name and automatic schema detection.
3. Run the SQL files in order, from 00 to 07. Each file tells you what result to expect.
4. Run [company_details.py](python/company_details.py) in Google Colab. You don't need an API key.

## 🤖 How I Used AI

I used Claude as an assistant to write first drafts of queries and code faster. I define the question, then check the joins, totals and definitions before sharing anything. I'm responsible for the result.
