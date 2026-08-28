-- E-Commerce Sales & Customer Analytics
-- BEGINNER SQL QUESTIONS (25)
-- Covers: SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, BETWEEN, IN, LIKE,
--         IS NULL, CASE WHEN, basic aggregate functions

-- Q1. List all customers with their city and state.
SELECT customer_id, first_name, last_name, city, state
FROM customers;

-- Q2. Find all customers from the state of 'Karnataka'.
SELECT customer_id, first_name, last_name, city, state
FROM customers
WHERE state = 'Karnataka';

-- Q3. List all products priced above 5000.
SELECT product_id, product_name, category, price
FROM products
WHERE price > 5000;

-- Q4. List all products between 1000 and 5000 in price.
SELECT product_id, product_name, price
FROM products
WHERE price BETWEEN 1000 AND 5000;

-- Q5. Show all distinct product categories.
SELECT DISTINCT category
FROM products;

-- Q6. Show the 10 most recent orders.
SELECT order_id, customer_id, order_date, total_amount
FROM orders
ORDER BY order_date DESC
LIMIT 10;

-- Q7. Find all orders that were cancelled or returned.
SELECT order_id, customer_id, order_status, order_date
FROM orders
WHERE order_status IN ('Cancelled', 'Returned');

-- Q8. Find all customers whose first name starts with 'A'.
SELECT customer_id, first_name, last_name
FROM customers
WHERE first_name LIKE 'A%';

-- Q9. Find all customers whose email contains 'gmail'.
SELECT customer_id, email
FROM customers
WHERE email LIKE '%gmail%';

-- Q10. Find products that have never been sold (no matching order_items).
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- Q11. Show total number of customers.
SELECT COUNT(*) AS total_customers
FROM customers;

-- Q12. Show the total number of orders placed.
SELECT COUNT(*) AS total_orders
FROM orders;

-- Q13. Show the total revenue from all orders (sum of total_amount).
SELECT SUM(total_amount) AS total_revenue
FROM orders;

-- Q14. Find the average order value across all orders.
SELECT AVG(total_amount) AS average_order_value
FROM orders;

-- Q15. Find the highest-priced product.
SELECT MAX(price) AS highest_price
FROM products;

-- Q16. Find the lowest-priced product.
SELECT MIN(price) AS lowest_price
FROM products;

-- Q17. List all orders placed in the year 2024.
SELECT order_id, customer_id, order_date
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 2024;

-- Q18. Show each customer's full name as a single column.
SELECT customer_id, CONCAT(first_name, ' ', last_name) AS full_name
FROM customers;

-- Q19. Label each order as 'High Value' (>10000) or 'Normal' using CASE.
SELECT order_id, total_amount,
       CASE
           WHEN total_amount > 10000 THEN 'High Value'
           ELSE 'Normal'
       END AS order_type
FROM orders;

-- Q20. Find all payments made using UPI.
SELECT payment_id, order_id, payment_method, amount_paid
FROM payments
WHERE payment_method = 'UPI';

-- Q21. Find customers who have no phone number recorded.
SELECT customer_id, first_name, last_name
FROM customers
WHERE phone IS NULL;

-- Q22. List the 5 cheapest active products.
SELECT product_id, product_name, price
FROM products
WHERE is_active = TRUE
ORDER BY price ASC
LIMIT 5;

-- Q23. Count how many products exist in each category.
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category;

-- Q24. Find all orders with a discount greater than 0.
SELECT order_id, total_amount, discount_amount
FROM orders
WHERE discount_amount > 0;

-- Q25. Show customer signup dates sorted from oldest to newest.
SELECT customer_id, first_name, last_name, signup_date
FROM customers
ORDER BY signup_date ASC;
