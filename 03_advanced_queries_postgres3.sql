-- =====================================================================
-- E-Commerce Sales & Customer Analytics
-- ADVANCED SQL QUESTIONS (10)
-- Covers: ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, running totals,
--         moving averages, Top-N per group, CTEs, recursive CTE,
--         cohort analysis, customer segmentation

-- Q66. Rank customers by total revenue using RANK().
-- Explanation: RANK() assigns the same rank to ties and skips the next rank number.
WITH customer_revenue AS (
    SELECT customer_id, SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY customer_id
)
SELECT customer_id, revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM customer_revenue
ORDER BY revenue_rank
LIMIT 20;

-- Q67. Rank customers by revenue using DENSE_RANK() (no gaps in ranking).
WITH customer_revenue AS (
    SELECT customer_id, SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY customer_id
)
SELECT customer_id, revenue,
       DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_dense_rank
FROM customer_revenue
ORDER BY revenue_dense_rank
LIMIT 20;

-- Q68. Assign a unique row number to each order per customer, ordered by date
-- (used to identify each customer's 1st, 2nd, 3rd... order).
SELECT order_id, customer_id, order_date,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_sequence
FROM orders;

-- Q69. Find each customer's first order using ROW_NUMBER() (alternative to MIN()).
WITH numbered_orders AS (
    SELECT order_id, customer_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
    FROM orders
)
SELECT customer_id, order_id, order_date AS first_order_date
FROM numbered_orders
WHERE rn = 1;

-- Q70. Find the top 3 products by revenue within each category.
-- Explanation: PARTITION BY category resets the ranking for every category.
WITH product_revenue AS (
    SELECT p.category, p.product_id, p.product_name,
           SUM(oi.line_total) AS revenue
    FROM order_items oi
    INNER JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM product_revenue
)
SELECT category, product_name, revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY category, rnk;

-- Q71. Calculate a running (cumulative) total of revenue by order date.
-- Explanation: SUM() OVER (ORDER BY ...) accumulates values as it moves through rows.
WITH daily_revenue AS (
    SELECT order_date, SUM(total_amount) AS revenue
    FROM orders
    GROUP BY order_date
)
SELECT order_date, revenue,
       SUM(revenue) OVER (ORDER BY order_date) AS running_total_revenue
FROM daily_revenue
ORDER BY order_date;

-- Q72. Calculate a 7-day moving average of daily revenue.
-- Explanation: ROWS BETWEEN defines a sliding window of the current row and
-- the 6 rows before it.
WITH daily_revenue AS (
    SELECT order_date, SUM(total_amount) AS revenue
    FROM orders
    GROUP BY order_date
)
SELECT order_date, revenue,
       ROUND(AVG(revenue) OVER (ORDER BY order_date
             ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS moving_avg_7day
FROM daily_revenue
ORDER BY order_date;

-- Q73. Calculate month-over-month revenue growth (%) using LAG().
-- Explanation: LAG() looks at the previous row's value (last month's revenue)
-- so we can compare it to the current month. TO_CHAR replaces DATE_FORMAT.
WITH monthly_revenue AS (
    SELECT TO_CHAR(order_date, 'YYYY-MM') AS order_month,
           SUM(total_amount) AS revenue
    FROM orders
    GROUP BY order_month
)
SELECT order_month, revenue,
       LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month), 2) AS mom_growth_pct
FROM monthly_revenue
ORDER BY order_month;

-- Q74. For each customer, find the number of days between their current and next order (LEAD()).
-- Explanation: subtracting two DATE values in PostgreSQL yields an integer
-- number of days directly, so DATEDIFF() is not needed.
WITH customer_orders AS (
    SELECT customer_id, order_id, order_date,
           LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date
    FROM orders
)
SELECT customer_id, order_id, order_date, next_order_date,
       (next_order_date - order_date) AS days_to_next_order
FROM customer_orders
WHERE next_order_date IS NOT NULL
ORDER BY customer_id, order_date;

-- Q75. Find the second order for every customer using LAG()/ROW_NUMBER().
WITH numbered AS (
    SELECT order_id, customer_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
    FROM orders
)
SELECT customer_id, order_id, order_date
FROM numbered
WHERE rn = 2;

-- Q76. Find the top 10 customers by revenue, per customer segment (Top-N per group).
WITH revenue_by_customer AS (
    SELECT c.customer_id, c.customer_segment,
           CONCAT(c.first_name,' ',c.last_name) AS customer_name,
           SUM(o.total_amount) AS revenue
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status != 'Cancelled'
    GROUP BY c.customer_id, c.customer_segment, customer_name
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_segment ORDER BY revenue DESC) AS rnk
    FROM revenue_by_customer
)
SELECT customer_segment, customer_name, revenue, rnk
FROM ranked
WHERE rnk <= 10
ORDER BY customer_segment, rnk;

