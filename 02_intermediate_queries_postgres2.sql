-- E-Commerce Sales & Customer Analytics
-- INTERMEDIATE SQL QUESTIONS (40)
-- Covers: GROUP BY, HAVING, INNER JOIN, LEFT JOIN, multiple joins,
--         subqueries, CTEs, date functions, string functions,
--         conditional aggregation

-- Q26. What is the total revenue by product category.
SELECT p.category, SUM(oi.line_total) AS category_revenue
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q27. What is the monthly revenue trend.
SELECT TO_CHAR(order_date, 'YYYY-MM') AS order_month,
       SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month;

-- Q28. Which products generate the highest revenue.(Top 10)
SELECT p.product_id, p.product_name, SUM(oi.line_total) AS revenue
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 10;

-- Q29. Which customers have placed the most orders.(Top 10)
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       COUNT(o.order_id) AS total_orders
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_orders DESC
LIMIT 10;

-- Q30. What is the average order value per customer segment.
SELECT c.customer_segment, AVG(o.total_amount) AS avg_order_value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_segment;

-- Q31. Find the top 10 customers by total revenue.
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('Cancelled')
GROUP BY c.customer_id, customer_name
ORDER BY total_spent DESC
LIMIT 10;

-- Q32. Which category generates the most sales volume (quantity).
SELECT p.category, SUM(oi.quantity) AS total_units_sold
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_units_sold DESC;

-- Q33. What is the overall cancellation rate.
SELECT
    ROUND(
      100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*)
    , 2) AS cancellation_rate_pct
FROM orders;

-- Q34. Which month had the highest total sales?
SELECT TO_CHAR(order_date, 'YYYY-MM') AS order_month,
       SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY order_month
ORDER BY monthly_revenue DESC
LIMIT 1;

-- Q35. Find customers who have never placed an order.
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q36. Find the second-highest priced product using a subquery.
SELECT MAX(price) AS second_highest_price
FROM products
WHERE price < (SELECT MAX(price) FROM products);

-- Q37. Find products priced above the average product price.
SELECT product_id, product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Q38. Find customers whose total spending is above the average customer spend.
WITH customer_spend AS (
    SELECT customer_id, SUM(total_amount) AS total_spent
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY customer_id
)
SELECT customer_id, total_spent
FROM customer_spend
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_spend)
ORDER BY total_spent DESC;

-- Q39. Find each customer's first order date.
SELECT customer_id, MIN(order_date) AS first_order_date
FROM orders
GROUP BY customer_id;

-- Q40. Find each customer's most recent order date.
SELECT customer_id, MAX(order_date) AS last_order_date
FROM orders
GROUP BY customer_id;

-- Q41. Find categories with total revenue greater than 1,000,000.
SELECT p.category, SUM(oi.line_total) AS revenue
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
HAVING SUM(oi.line_total) > 1000000
ORDER BY revenue DESC;

-- Q42. Find customers with more than 5 orders.
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 5
ORDER BY order_count DESC;

-- Q43. List orders together with the customer's name and city (multi-table join).
SELECT o.order_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       c.city, o.order_date, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC
LIMIT 20;

-- Q44. List each order with its payment method and payment status.
SELECT o.order_id, o.order_status, p.payment_method, p.payment_status
FROM orders o
INNER JOIN payments p ON o.order_id = p.order_id;

-- Q45. Find the distribution of orders by payment method.
SELECT payment_method, COUNT(*) AS num_orders,
       SUM(amount_paid) AS total_collected
FROM payments
GROUP BY payment_method
ORDER BY num_orders DESC;

-- Q46. Find the number of orders by order status.
SELECT order_status, COUNT(*) AS num_orders
FROM orders
GROUP BY order_status
ORDER BY num_orders DESC;

-- Q47. Find repeat customers (customers with more than 1 order).
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Q48. Calculate the percentage of repeat customers out of all customers who ordered.
WITH order_counts AS (
    SELECT customer_id, COUNT(*) AS order_count
    FROM orders
    GROUP BY customer_id
)
SELECT
    ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_customer_pct
FROM order_counts;

-- Q49. Find the top 3 best-selling products by quantity in each category.
SELECT p.category, p.product_name, SUM(oi.quantity) AS units_sold
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category, p.product_name
ORDER BY p.category, units_sold DESC;

-- Q50. Find customers who placed orders in both 2024 and 2025.
SELECT customer_id
FROM orders
WHERE EXTRACT(YEAR FROM order_date) IN (2024, 2025)
GROUP BY customer_id
HAVING COUNT(DISTINCT EXTRACT(YEAR FROM order_date)) = 2;

-- Q51. Find the average number of items per order.
SELECT ROUND(COUNT(*) * 1.0 / (SELECT COUNT(*) FROM orders), 2) AS avg_items_per_order
FROM order_items;

-- Q52. Find total revenue generated per city.
SELECT shipping_city, SUM(total_amount) AS revenue
FROM orders
GROUP BY shipping_city
ORDER BY revenue DESC;

-- Q53. Find the number of new customers acquired each month.
SELECT TO_CHAR(signup_date, 'YYYY-MM') AS signup_month, COUNT(*) AS new_customers
FROM customers
GROUP BY signup_month
ORDER BY signup_month;

-- Q54. Find orders where the discount was more than 20% of the subtotal.
WITH order_subtotal AS (
    SELECT o.order_id, o.discount_amount,
           SUM(oi.line_total) AS subtotal
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.discount_amount
)
SELECT order_id, subtotal, discount_amount,
       ROUND(100.0 * discount_amount / subtotal, 2) AS discount_pct
FROM order_subtotal
WHERE subtotal > 0 AND discount_amount / subtotal > 0.20;

-- Q55. Find products that belong to the 'Electronics' category and cost more than 20000.
SELECT product_name, price
FROM products
WHERE category = 'Electronics' AND price > 20000;

-- Q56. Find the number of orders placed on weekends vs weekdays.
SELECT
    CASE WHEN EXTRACT(DOW FROM order_date) IN (0,6) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    COUNT(*) AS num_orders
FROM orders
GROUP BY day_type;

-- Q57. Find customers whose name contains 'sh' (string function LOWER + LIKE).
SELECT customer_id, first_name, last_name
FROM customers
WHERE LOWER(first_name) LIKE '%sh%';

-- Q58. Find the length of each product name (string function LENGTH).
SELECT product_id, product_name, LENGTH(product_name) AS name_length
FROM products
ORDER BY name_length DESC
LIMIT 10;

-- Q59. Find total revenue and total orders per payment status.
SELECT payment_status, COUNT(*) AS num_payments, SUM(amount_paid) AS total_amount
FROM payments
GROUP BY payment_status;

-- Q60. Find the average discount amount given per order status.
SELECT order_status, ROUND(AVG(discount_amount), 2) AS avg_discount
FROM orders
GROUP BY order_status;

-- Q61. Find customers who live in the same city as customer_id = 1.
SELECT customer_id, first_name, last_name, city
FROM customers
WHERE city = (SELECT city FROM customers WHERE customer_id = 1)
  AND customer_id != 1;

-- Q62. Find the number of distinct products each customer has purchased.
SELECT o.customer_id, COUNT(DISTINCT oi.product_id) AS distinct_products
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.customer_id
ORDER BY distinct_products DESC
LIMIT 10;

-- Q63. Find orders with more than 3 different products (using HAVING on a join).
SELECT o.order_id, COUNT(oi.product_id) AS num_products
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id
HAVING COUNT(oi.product_id) > 3;

-- Q64. Find the earliest and latest order date in the dataset.
SELECT MIN(order_date) AS earliest_order, MAX(order_date) AS latest_order
FROM orders;

-- Q65. Find revenue contribution of each customer segment as a percentage of total revenue.
WITH segment_revenue AS (
    SELECT c.customer_segment, SUM(o.total_amount) AS revenue
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_segment
)
SELECT customer_segment, revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total
FROM segment_revenue;
