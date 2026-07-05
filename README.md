# Olist Customer Retention Analysis

I built this project to understand why repeat purchasing is so low in the Olist marketplace and to identify the customer, product, and delivery factors connected with stronger retention.

The main question behind the analysis was:

> What makes a customer more likely to place a second order?

## Project Overview

The analysis was completed in PostgreSQL and Python using the Brazilian Olist e-commerce dataset.

I used SQL to calculate repeat-customer rates, measure the time between purchases, build monthly cohorts, and compare retention across states, product categories, and first-order delivery outcomes.

The results were then visualized in Python using pandas, matplotlib, seaborn, and Jupyter Notebook.

## Tools Used

- PostgreSQL
- SQL
- Python
- pandas
- matplotlib
- seaborn
- Jupyter Notebook

## Data

The project uses the public Brazilian E-Commerce Dataset by Olist.

The main tables used were:

- customers
- orders
- order items
- products

For retention analysis, I used `customer_unique_id` rather than `customer_id` because it identifies the same customer across multiple orders.

Only delivered orders were included in the main retention calculations.

## Questions I Analyzed

The project focuses on the following questions:

- What percentage of customers place more than one order?
- How long does it usually take a customer to return?
- What does monthly cohort retention look like?
- Which states have stronger repeat-purchase rates?
- Which product categories are more likely to generate repeat customers?
- Does the first delivery experience affect whether a customer returns?

## Main Findings

There were 93,358 customers with at least one delivered order.

Only 2,801 of those customers placed more than one order, giving an overall repeat-customer rate of 3.00%.

This means approximately 97% of customers purchased only once.

Among repeat-purchase events:

- 50.48% happened within 30 days
- 62.02% happened within 60 days
- 69.01% happened within 90 days
- 83.72% happened within 180 days

I used 90 days as the main retention window because it captured most repeat purchases without making the window too broad.

Monthly cohort retention was generally below 1% after the first purchase month, which confirms that weak retention was not limited to a few specific cohorts.

## Cohort Retention

The cohort analysis groups customers by the month of their first delivered order and tracks whether they returned in later months.

![Cohort retention heatmap](images/cohort_retention_heatmap.png)

The heatmap shows a sharp drop after month zero. In most cohorts, fewer than 1% of customers returned in the following months.

## Average Retention Trend

![Average retention trend](images/average_retention_trend.png)

The average retention trend confirms that most repeat activity happens early and remains low after the initial purchase.

## Repeat Rate by State

![Repeat-customer rate by state](images/state_repeat_rate.png)

Among states with at least 500 customers:

- Mato Grosso had the highest repeat rate at 3.27%
- Rio de Janeiro followed at 3.25%
- São Paulo had a repeat rate of 3.10%

The lowest rates were:

- Ceará at 1.59%
- Paraíba at 1.98%
- Maranhão at 2.00%

The differences are noticeable, but even the strongest states remained close to 3%. This suggests that low retention is a broad issue rather than a problem concentrated in one region.

## Repeat Rate by Product Category

![Repeat-customer rate by product category](images/category_repeat_rate.png)

Household appliances had the highest repeat-customer rate at 7.27%.

The next strongest categories were:

- fashion bags and accessories at 2.96%
- bed, bath, and table at 2.72%

The weakest categories included:

- consoles and games at 0.39%
- electronics at 0.40%
- cool stuff at 0.45%

The category results suggest that repeat behavior depends partly on the type of product purchased. Categories tied to household use or replenishment appear more likely to generate repeat orders than durable or occasional-purchase categories.

## First Delivery Experience

![Delivery retention comparison](images/delivery_retention.png)

Customers whose first delivery arrived on time had a repeat-customer rate of 3.04%.

Customers whose first delivery arrived late had a repeat rate of 2.55%.

That is a difference of 0.49 percentage points, or roughly 19% higher retention for customers with an on-time first delivery.

This does not prove that delivery delays directly cause churn, but it does show a meaningful relationship between the first delivery experience and repeat purchasing.

## Business Recommendations

### Focus on the second purchase

The biggest opportunity is converting first-time buyers into second-time buyers.

A practical retention campaign could include:

- a follow-up message within 30 days
- product recommendations based on the first purchase
- a limited-time second-order incentive
- reminders before the 90-day window closes

### Improve delivery reliability

Because customers with on-time first deliveries had stronger repeat behavior, Olist should monitor sellers and logistics partners with high delay rates.

Customers affected by late first deliveries could receive proactive service recovery, such as a message, credit, or targeted offer.

### Use category-specific campaigns

Retention strategies should reflect the type of product purchased.

For example:

- household categories may respond well to cross-selling and reorder reminders
- electronics and gaming categories may respond better to accessory recommendations
- low-repeat categories may need stronger second-purchase incentives

### Track retention as a regular KPI

Useful retention metrics include:

- repeat-customer rate
- second-purchase conversion rate
- 30-day, 60-day, and 90-day repeat rates
- cohort retention by month
- repeat rate by product category
- repeat rate by delivery status

## Repository Structure

```text
olist-retention-analysis/
├── README.md
├── sql/
│   ├── 01_schema.sql
│   ├── 02_retention_baseline.sql
│   ├── 03_cohort_analysis.sql
│   └── 04_segment_analysis.sql
├── notebook/
│   └── retention_analysis.ipynb
├── images/
│   ├── average_retention_trend.png
│   ├── category_repeat_rate.png
│   ├── cohort_retention_heatmap.png
│   ├── delivery_retention.png
│   └── state_repeat_rate.png
└── data/
    ├── README.md
    ├── category_repeat_rates.csv
    ├── cohort_retention.csv
    ├── delivery_retention.csv
    └── state_repeat_rates.csv

```

## Conclusion

The main retention challenge in the Olist dataset is turning first-time buyers into repeat customers.

Only 3.00% of customers placed more than one delivered order, and most repeat activity happened within the first 90 days.

The clearest opportunities are to improve the first delivery experience, contact customers soon after their first purchase, and use category-specific recommendations to encourage a second order.