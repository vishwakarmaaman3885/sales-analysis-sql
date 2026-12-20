# E-commerce Sales Analysis (MySQL)

SQL analysis of 2025 online-store orders: how much revenue was really earned, what hurts it, and who the best customers are.

> **Note:** the dataset is synthetic (generated for practice) and deliberately messy, so the numbers describe this dataset, not a real company.

## Dataset
- `data/sales_orders.csv`: 912 raw orders, 15 columns (customer, city, product, category, quantity, price, dates, status, payment method, review score)
- Data issues found and fixed in SQL: 12 duplicate rows, 10 missing quantities, inconsistent city spacing and capitalization, inconsistent payment method case
- After cleaning: **890 orders** (764 delivered, 80 cancelled, 46 returned)

## Tools and SQL skills
MySQL 8, MySQL Workbench

- Data cleaning: `TRIM`, `DISTINCT`, `NULLIF`, `CONCAT`, `SUBSTRING`
- Aggregation and conditional aggregation: `GROUP BY`, `SUM(CASE WHEN ...)`
- CTEs (single and multiple)
- Window functions: `LAG`, `DENSE_RANK`, `NTILE`, running totals with `SUM() OVER`

## Project structure
```
sql/01_data_cleaning.sql   -> raw table to clean table
sql/02_analysis.sql        -> 9 business questions
data/sales_orders.csv      -> raw data
```

## Business questions and key findings
| # | Question | Finding |
|---|---|---|
| 1 | Revenue by category | Total delivered revenue is **16.7M**. Electronics is **~68%** of it, so the business depends on one category |
| 2 | Value lost to cancellations and returns | **14.5%** of order value (2.84M) never became revenue: 9.1% cancelled, 5.4% returned |
| 3 | Cancellation rate by payment method | Debit card cancels most (**11.06%**), credit card least (**7.04%**) |
| 4 | Late deliveries | **66%** of delivered orders arrived after the promised date. Review scores were almost the same for late (3.65) and on-time (3.71) orders |
| 5 | Top customers | C018 (735K), C006 (677K), C005 (624K). Cancelled and returned orders must be excluded or the ranking changes |
| 6 | Month-over-month growth | Revenue fell about 46% from March to October, then jumped **+33%** in November |
| 7 | Late rate by state | 64% to 69% across states, so late delivery is company-wide, not tied to one state |
| 8 | Running total | **54%** of annual revenue was earned by the end of June |
| 9 | Pareto analysis | The top 20% of customers make **65%** of revenue, and the top 40% make 84% |

## Recommendations
1. Reduce dependence on Electronics by promoting Furniture and Accessories.
2. Investigate cancellations, starting with debit card checkout.
3. Review the logistics process: two out of three orders miss the promised date.
4. Start a loyalty program for the top 20% of customers, who drive most of the revenue.

## How to run
1. Load `data/sales_orders.csv` into MySQL as table `sales_orders` (Workbench Table Data Import Wizard).
2. Run `sql/01_data_cleaning.sql` (expect 890 rows in `sales_clean`).
3. Run the queries in `sql/02_analysis.sql`.
