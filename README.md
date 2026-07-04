# Retail Operations SQL Analytics
### Revenue, Customer & Inventory Intelligence | MySQL | Northwind Database

![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![Status](https://img.shields.io/badge/Status-Complete-green)
![Queries](https://img.shields.io/badge/Queries-20-orange)
![Modules](https://img.shields.io/badge/Modules-5-purple)

---

## Project Overview

A structured SQL analytics project answering 20 business questions across
5 modules using the Northwind relational database. Each query is tied to a
specific business question with documented findings and actionable
implications — designed to demonstrate production-level SQL skills for
Data Analyst roles.

---

## Database Schema

5 core tables | 230+ records across orders, customers, products, suppliers

```
customers       → 29 records  | id, company, city, country_region
orders          → 48 records  | id, customer_id, employee_id, order_date, shipped_date
order_details   → 58 records  | order_id, product_id, quantity, unit_price, discount
products        → 45 records  | id, product_name, category, list_price, reorder_level
suppliers       → 10 records  | id, company, country_region
```

---

## Business Questions Answered

### Module 1 — Revenue Analysis
| # | Question | Key Finding |
|---|---|---|
| Q1 | Total revenue per year | $68,137 across 40 orders in 2006 |
| Q2 | Monthly revenue trend | March alone = 47.86% of annual revenue |
| Q3 | Revenue by product category | Beverages = 56.15% of total revenue |
| Q4 | Top 5 customers by revenue | Top 2 customers = 42.9% of revenue |

### Module 2 — Customer Analysis
| # | Question | Key Finding |
|---|---|---|
| Q5 | Average orders per customer | 53% customers are Low Frequency (1–2 orders) |
| Q6 | Churn risk segmentation | Ming-Yang Xie ($13,800) flagged Needs Attention |
| Q7 | AOV by country | $1,602 AOV, 100% US-based customer base |
| Q8 | Customer lifetime value | 2 Platinum customers drive 42.9% of revenue |

### Module 3 — Product & Inventory Analysis
| # | Question | Key Finding |
|---|---|---|
| Q9 | Top revenue products | NT Coffee = 43.88% of total revenue |
| Q10 | Understocked products | 17 products (37.8%) completely out of stock |
| Q11 | Discount rate by category | Zero discounts — full list price across all categories |
| Q12 | Discontinued product audit | Discontinued flag unpopulated — data quality finding |

### Module 4 — Operational Efficiency
| # | Question | Key Finding |
|---|---|---|
| Q13 | Shipping delay by month | March 20% late rate during peak revenue month |
| Q14 | Employee performance | Top 2 reps handle 61.97% of total revenue |
| Q15 | Late shipment by order size | Enterprise orders 0% late, Medium tier 12.5% late |
| Q16 | Freight cost by region | NV (15.21%) and CO (14.01%) flagged High Cost |

### Module 5 — Advanced Analytics
| # | Question | Key Finding |
|---|---|---|
| Q17 | Customer ranking with window functions | Top 5 = 68.79% cumulative revenue |
| Q18 | Cumulative monthly revenue | 50% milestone hit in March, 85% by April |
| Q19 | Month-over-month growth rate | March +1,354% spike, May -90.76% collapse |
| Q20 | Top product per category (CTE) | 64.3% of categories are single-product Monopolies |

---

## Key Business Findings

- **Revenue concentration risk:** Top 2 customers + top 1 product + top 1
  category together account for overlapping slabs of the same $68,137 —
  the business has compounding single points of failure at customer,
  product, and category level simultaneously
- **Seasonal volatility:** 85% of annual revenue lands in just 2 months
  (March + April) with MoM swings ranging from +1,354% to -90.76%
- **Inventory crisis:** 37.8% of active products are completely out of
  stock — NT Tea out of stock in the top revenue category is highest
  priority restock
- **Logistics inefficiency:** NV and CO freight costs consume 15.21% and
  14.01% of revenue — well above the 10% High Cost threshold
- **Data quality flags:** Zero discounts recorded, discontinued flag
  unpopulated, April–June shipped_date = order_date anomaly — three
  separate data governance issues identified and documented

---

## SQL Concepts Demonstrated

| Concept | Queries |
|---|---|
| Multi-table JOINs (3+ tables) | Q4, Q5, Q6, Q8, Q12, Q14 |
| Window functions — RANK, DENSE_RANK, ROW_NUMBER | Q3, Q7, Q9, Q17, Q20 |
| SUM() OVER() — running totals | Q17, Q18 |
| LAG() — period-over-period comparison | Q19 |
| PARTITION BY — within-group calculations | Q20 |
| CTE (Common Table Expression) | Q20 |
| Derived tables in FROM clause | Q7, Q15, Q18, Q19 |
| CASE WHEN — segmentation and classification | Q5, Q6, Q8, Q10, Q11, Q13, Q15, Q16 |
| COALESCE() — NULL handling | Q10 |
| NULLIF() — division by zero prevention | Q8, Q19 |
| DATEDIFF / DATE_SUB — date arithmetic | Q6, Q8, Q13 |
| Correlated subqueries | Q6, Q14 |
| HAVING vs WHERE | Q10, Q14, Q16 |
| Conditional aggregation SUM(CASE WHEN) | Q13, Q15 |
| Gross vs net revenue comparison | Q11 |

---

## Tech Stack

- **Database:** MySQL 8.0
- **IDE:** MySQL Workbench + VS Code (SQLTools)
- **Version Control:** Git + GitHub
- **Dataset:** Northwind (mywind MySQL port)
- **Documentation:** Markdown

---

## Repository Structure

```
retail-sql-analytics/
├── queries/
│   ├── 01_revenue_analysis.sql
│   ├── 02_customer_analysis.sql
│   ├── 03_product_inventory.sql
│   ├── 04_operational_efficiency.sql
│   └── 05_advanced_analytics.sql
├── results/
│   ├── 01_revenue_results.csv
│   ├── 02_customer_results.csv
│   ├── 03_product_results.csv
│   ├── 04_operational_results.csv
│   └── 05_advanced_results.csv
├── insights/
│   └── business_insights.md
├── schema/
│   └── northwind_setup.sql
│   └── Retail_SQL_Analytics_Case_Study.pdf
└── README.md
```

---

## Resume Bullets

> *Designed and executed 20 SQL queries across 5 analytical modules
> (window functions, CTEs, correlated subqueries, derived tables) on a
> normalized 5-table retail schema — uncovering compounding revenue
> concentration risk across customer, product, and category dimensions.*

> *Identified 37.8% product stock-out rate, 15.21% freight-to-revenue
> inefficiency in key states, and three data quality issues — findings
> documented as a structured business insights report with actionable
> recommendations per module.*