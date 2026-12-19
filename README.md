# Turning Losses into Loyalty: Analyzing Churn Risk in Subscription-Based Services

A business case study on customer churn for a subscription-based fitness and wellness startup (yoga, gym, nutrition).
The project uses **SQL** for analysis and **Excel** for an interactive dashboard, and ends with business recommendations.

![Dashboard preview]<img width="1076" height="859" alt="dashboard_preview" src="https://github.com/user-attachments/assets/c8a88337-9327-4d47-ada7-1fc1cf342716" />


## Business Problem
The management team of a fitness and wellness startup is worried about rising customer churn.
As a junior data analyst, the goal is to find **who is leaving, when, and why**, and to suggest how to keep customers.

## Tools Used
| Tool | Purpose |
|------|---------|
| MySQL | Data analysis with SQL queries |
| Microsoft Excel | Interactive dashboard (formula-driven charts, KPIs, filters) |
| Python (pandas, NumPy) | Generating the synthetic dataset |

## Dataset
`data/CustomerSubscriptions.csv` has **10,000 customers**. It is synthetic (AI/Python generated) and built so that churn follows realistic patterns.

| Column | Description |
|--------|-------------|
| CustomerID | Unique customer ID |
| Name | Customer name |
| Age | Age of customer |
| Gender | Male / Female / Other |
| SubscriptionType | Monthly, Quarterly, Yearly |
| SubscriptionDate | When the subscription started |
| LastLoginDate | Last time the customer accessed the service |
| TotalSessions | Total sessions (yoga/gym/consultation) attended |
| FeedbackScore | Rating from 1 to 10 |
| IsChurned | 1 = Churned, 0 = Active |

## Project Structure
```
├── README.md
├── data/
│   └── CustomerSubscriptions.csv      # dataset (10,000 rows)
├── sql/
│   ├── ChurnAnalysis.sql              # table creation + all queries
│   └── query_results/                 # each query's output as CSV
├── dashboard/
│   ├── ChurnDashboard.xlsx            # Excel dashboard
│   └── dashboard_preview.png          # screenshot
└── docs/
    └── ChurnSummary.txt               # insights and recommendations
```

## Part 1: SQL Analysis
All queries are in [`sql/ChurnAnalysis.sql`](sql/ChurnAnalysis.sql):

1. Active vs churned customers by SubscriptionType
2. Average FeedbackScore by SubscriptionType and Gender
3. Customers with fewer than 5 sessions AND feedback below 5
4. Customers who have not logged in for the past 60 days
5. Churn rate by SubscriptionType
6. Top 10 customers with the longest subscriptions
7. Age group-wise churn analysis
8. Bonus: monthly churn trend and dashboard KPIs

**How to run:** open MySQL Workbench, run `ChurnAnalysis.sql`, and import `data/CustomerSubscriptions.csv`
into the `CustomerSubscriptions` table (Table Data Import Wizard, or the `LOAD DATA` command in the script).
Queries that need "today" use `@as_of_date = '2026-12-19'` so the results stay reproducible.

## Part 2: Excel Dashboard
[`dashboard/ChurnDashboard.xlsx`](dashboard/ChurnDashboard.xlsx) includes:

- Donut chart: churned vs active customers
- Bar chart: churn rate by subscription type
- Line chart: monthly churn trend (by subscription date)
- Scatter plot: feedback score vs total sessions, coloured by churn
- KPIs: total customers, % churned, average feedback score, average days since last login
- Drop-down filters for Subscription Type, Gender and Age Group

Everything is formula-driven from the `Data` sheet, so the dashboard updates when you change a filter.

## Key Findings
| Insight | Result |
|---------|--------|
| Overall churn | **35.7%** (3,570 of 10,000) |
| Monthly vs Quarterly vs Yearly churn | **46.8%** vs 30.7% vs 15.8% |
| Age 18-25 churn | **47.2%**, the highest age group |
| Fewer than 5 sessions | **58.7%** churn, against 19.6% for 30+ sessions |
| Feedback below 5 | **51.9%** churn, against 24.4% for 8 and above |
| No login for 60+ days | **98.9%** of these customers have already churned |

## Recommendations
- Move Monthly customers to Quarterly or Yearly plans with discounts or a free month.
- Run an onboarding programme for young customers and for anyone with fewer than 5 sessions in month one.
- Send automatic re-engagement messages after 14-30 days of inactivity, before the 60-day mark.
- Follow up personally on every feedback score below 5.

Full write-up: [`docs/ChurnSummary.txt`](docs/ChurnSummary.txt)

## Limitations
- The dataset is **synthetic**, so the findings show the analysis method and not real business results.
- The Excel scatter plot uses a fixed random sample of 600 customers with a small jitter on feedback so overlapping points are visible.

## Author
**Your Name**, College Name, Course / Semester
