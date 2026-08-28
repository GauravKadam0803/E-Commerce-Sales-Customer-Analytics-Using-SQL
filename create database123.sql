-- =====================================================================
-- E-Commerce Sales & Customer Analytics
-- Database Schema (PostgreSQL)
-- =====================================================================
-- This script creates all 5 related tables:
--   customers  -> orders -> order_items -> products
--                 orders -> payments
--
CREATE DATABASE ecommerce_analytics;

-- Drop tables if they already exist (in dependency order, children first)
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ---------------------------------------------------------------------
-- 1. CUSTOMERS
-- Stores one row per customer who has registered on the platform.
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id      SERIAL PRIMARY KEY,
    first_name       VARCHAR(50)  NOT NULL,
    last_name        VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE,
    phone            VARCHAR(20),
    city             VARCHAR(50)  NOT NULL,
    state            VARCHAR(50)  NOT NULL,
    signup_date      DATE         NOT NULL,
    customer_segment VARCHAR(20)  NOT NULL DEFAULT 'Regular'  -- Regular, Premium, VIP
);

-- ---------------------------------------------------------------------
-- 2. PRODUCTS
-- Stores the product catalog.
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id      SERIAL PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category        VARCHAR(50)  NOT NULL,
    sub_category    VARCHAR(50),
    price           DECIMAL(10,2) NOT NULL,
    cost_price      DECIMAL(10,2) NOT NULL,
    stock_quantity  INT NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE
);

-- ---------------------------------------------------------------------
-- 3. ORDERS
-- Stores one row per order placed by a customer.
-- order_status: Delivered, Shipped, Processing, Cancelled, Returned
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id        SERIAL PRIMARY KEY,
    customer_id     INT NOT NULL,
    order_date      DATE NOT NULL,
    order_status    VARCHAR(20) NOT NULL DEFAULT 'Processing',
    shipping_city   VARCHAR(50),
    shipping_state  VARCHAR(50),
    total_amount    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 4. ORDER_ITEMS
-- Line items for each order (an order can have multiple products).
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id   SERIAL PRIMARY KEY,
    order_id        INT NOT NULL,
    product_id      INT NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,
    line_total      DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_orderitems_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_orderitems_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ---------------------------------------------------------------------
-- 5. PAYMENTS
-- One payment record per order (payment_status: Success, Failed, Refunded)
-- ---------------------------------------------------------------------
CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    order_id        INT NOT NULL UNIQUE,
    payment_date    DATE NOT NULL,
    payment_method  VARCHAR(30) NOT NULL,   -- Credit Card, Debit Card, UPI, Net Banking, COD, Wallet
    payment_status  VARCHAR(20) NOT NULL DEFAULT 'Success',
    amount_paid     DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- Helpful indexes for analytical queries
-- ---------------------------------------------------------------------
CREATE INDEX idx_orders_customer    ON orders(customer_id);
CREATE INDEX idx_orders_date        ON orders(order_date);
CREATE INDEX idx_orderitems_order   ON order_items(order_id);
CREATE INDEX idx_orderitems_product ON order_items(product_id);
CREATE INDEX idx_payments_order     ON payments(order_id);
CREATE INDEX idx_products_category  ON products(category);
