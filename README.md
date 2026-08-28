# E-Commerce Sales & Customer Analytics Using SQL

A portfolio-ready SQL data analytics project that simulates a real e-commerce
business: customers, products, orders, order items, and payments. Built to
demonstrate practical, interview-relevant SQL — from basic filtering to
window functions, cohort analysis, and customer segmentation — using postgradesql

---

## 📌 Project Overview

This project analyzes an e-commerce platform's sales and customer data to
answer real business questions: What's driving revenue? Who are our best
customers? Where are we losing orders? The project includes a full relational
database, ~9,000+ rows of internally-consistent sample data, 100 SQL
practice questions with answers, and a business insights report.

## 🎯 Business Problem

An e-commerce company wants to understand:
- Which products and categories drive the most revenue
- Who its most valuable and most loyal customers are
- Why orders get cancelled or returned, and how often
- How revenue and customer behavior change over time and by region

## 🎯 Objectives

- Design a normalized relational database for an e-commerce business
- Generate realistic, internally-consistent sample data
- Write SQL queries spanning beginner → advanced difficulty
- Translate query results into clear business insights and recommendations
- Package everything as a clean, reproducible GitHub portfolio project

## 🗂️ Dataset Description

| Table | Rows | Description |
|---|---|---|
| `customers` | 500 | Customer profile: name, contact, location, signup date, segment |
| `products` | 100 | Product catalog: name, category, price, cost, stock |
| `orders` | 2,000 | One row per order: date, status, shipping location, totals |
| `order_items` | 4,505 | Line items per order (product, quantity, price) |
| `payments` | 2,000 | One payment record per order: method, status, amount |

Data is synthetically generated but designed to be **internally consistent**:
order totals always equal the sum of their line items minus any discount,
every order has exactly one payment, and all foreign keys are valid (verified
programmatically before publishing this dataset).

## 🗃️ Database Schema

```
customers
    |
    |──1:N──▶ orders
                  |
                  |──1:N──▶ order_items ──N:1──▶ products
                  |
                  |──1:1──▶ payments
```

**Table relationships explained simply:**
- **customers → orders**: one customer can place many orders (1-to-many).
- **orders → order_items**: one order can contain many product line items (1-to-many).
- **order_items → products**: each line item points to exactly one product (many-to-1).
- **orders → payments**: each order has exactly one payment record (1-to-1).


## 🛠️ Tools Used

-(window functions, CTEs, recursive CTEs)
- Plain SQL scripts (no ORM, no external BI tool required)
- Any MySQL client (MySQL Workbench, DBeaver, CLI) to run and explore

## 🧠 SQL Skills Demonstrated

`SELECT` · `WHERE` · `GROUP BY` · `HAVING` · `ORDER BY` · `CASE WHEN` ·
Aggregate functions (`SUM`, `AVG`, `COUNT`, `MIN`, `MAX`) · `INNER JOIN` ·
`LEFT JOIN` · Self joins · Subqueries · Common Table Expressions (CTEs) ·
Recursive CTEs · Window functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`,
`NTILE`, `LAG`, `LEAD`) · Running totals & moving averages · `SUM() OVER()` /
`COUNT() OVER()` · Date functions (`DATE_FORMAT`, `DATEDIFF`, `YEAR`,
`QUARTER`) · String functions (`CONCAT`, `LIKE`, `LENGTH`) · `IS NULL`
handling · Conditional aggregation · `UNION` · `EXISTS` / `NOT EXISTS` ·
Cohort analysis · RFM-style customer segmentation

## ❓ Key Business Questions Answered

- What is total and monthly revenue, and how is it trending?
- Which products and categories generate the most revenue?
- Who are the top customers by order count and by revenue?
- What is the average order value, and how does it vary by segment?
- What is the cancellation rate and return rate?
- Which customers have never ordered, and which are at risk of churn?
- How does month-over-month revenue growth look?
- What is the top-selling product in each category, and in each month?
- What percentage of customers are repeat buyers?
- How can customers be segmented by recency, frequency, and monetary value (RFM)?


## 💡 Key Insights (Summary)

- Electronics drives ~70% of total revenue — the business is concentrated in one category.
- 66.75% of customers are repeat buyers — strong retention signal.
- Sales peak sharply in Oct–Dec (festive season) — a predictable seasonal pattern.
- 9.3% cancellation rate + 6.95% return rate ≈ 16% of orders don't convert to final revenue.
- 20% of customers have never placed an order — a clear re-engagement opportunity.
- UPI is the leading payment method (~31% of transactions).


## 🔁 Project Workflow

1. Designed the relational schema (5 tables, PK/FK constraints) → `database/create_database.sql`
2. Generated realistic, internally-consistent sample data → `data/sample_data.sql`
3. Wrote 100 SQL queries across 3 difficulty levels → `queries/`
4. Ran the queries and translated results into business insights → `insights/`
5. Documented everything for a GitHub portfolio and interview prep
 
## 🚀 Future Improvements

- Add a `product_reviews` table to analyze ratings vs. return rate
- Build a Power BI / Tableau dashboard on top of these queries
- Add a `marketing_campaigns` table to measure campaign ROI
- Automate the insights report generation with a Python script
- Add stored procedures/views for the most frequently reused queries

