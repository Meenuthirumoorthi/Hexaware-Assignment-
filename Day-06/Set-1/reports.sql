-- ============================================================================
-- Day 6 - Set 1: Retail Sales Reporting (SQL Server 2025 / 2022+)
-- File: reports.sql
-- Purpose:
--   Self-contained setup (customers, products, orders, order_items, payments)
--   + 8 Reporting Queries (Task 1)
--   + Customer-friendly string/date/math formatting (Task 2)
--   + NULL behaviour demonstration in COUNT(*), COUNT(col), AVG (Task 3)
-- ============================================================================

IF DB_ID('Day6_RetailSalesDB') IS NULL
BEGIN
    CREATE DATABASE Day6_RetailSalesDB;
END
GO

USE Day6_RetailSalesDB;
GO

IF OBJECT_ID('dbo.payments', 'U') IS NOT NULL DROP TABLE dbo.payments;
IF OBJECT_ID('dbo.order_items', 'U') IS NOT NULL DROP TABLE dbo.order_items;
IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL DROP TABLE dbo.orders;
IF OBJECT_ID('dbo.products', 'U') IS NOT NULL DROP TABLE dbo.products;
IF OBJECT_ID('dbo.customers', 'U') IS NOT NULL DROP TABLE dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id   INT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    email         VARCHAR(120) NULL,      -- intentionally nullable for NULL demo
    loyalty_tier  VARCHAR(20)  NULL       -- intentionally nullable for NULL demo
);

CREATE TABLE dbo.products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(120)   NOT NULL,
    category      VARCHAR(60)    NOT NULL,
    unit_price    DECIMAL(10,2)  NOT NULL,
    discount_pct  DECIMAL(5,2)   NULL     -- intentionally nullable for NULL demo
);

CREATE TABLE dbo.orders (
    order_id      INT PRIMARY KEY,
    customer_id   INT  NOT NULL REFERENCES dbo.customers(customer_id),
    order_date    DATE NOT NULL,
    order_status  VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.order_items (
    item_id       INT IDENTITY(1,1) PRIMARY KEY,
    order_id      INT           NOT NULL REFERENCES dbo.orders(order_id),
    product_id    INT           NOT NULL REFERENCES dbo.products(product_id),
    quantity      INT           NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.payments (
    payment_id    INT PRIMARY KEY,
    order_id      INT           NOT NULL REFERENCES dbo.orders(order_id),
    payment_date  DATE          NOT NULL,
    payment_mode  VARCHAR(30)   NOT NULL,
    paid_amount   DECIMAL(12,2) NOT NULL
);
GO

-- Seed Customers (C07 & C08 have NO orders)
INSERT INTO dbo.customers VALUES
(1, 'Aarav Mehta',    'Bengaluru', 'aarav@mail.com',   'Gold'),
(2, 'Priya Sharma',   'Mumbai',    'priya@mail.com',   'Platinum'),
(3, 'Rohan Nair',     'Bengaluru', NULL,               'Silver'),
(4, 'Sneha Kulkarni', 'Delhi',     'sneha@mail.com',   NULL),
(5, 'Vikram Joshi',   'Mumbai',    'vikram@mail.com',  'Gold'),
(6, 'Ananya Rao',     'Hyderabad', NULL,               NULL),
(7, 'Kiran Das',      'Delhi',     'kiran@mail.com',   'Silver'),
(8, 'Meera Iyer',     'Chennai',   'meera@mail.com',   NULL);

-- Seed Products (8 products across 4 categories)
INSERT INTO dbo.products VALUES
(101, 'Wireless Earbuds Pro',     'Electronics', 3500.00, 10.00),
(102, 'USB-C Fast Charger 65W',   'Electronics', 1800.00, NULL),
(103, 'Mechanical Keyboard',      'Electronics', 4500.00,  5.00),
(104, 'Arabica Coffee Beans 1kg', 'Groceries',    950.00, NULL),
(105, 'Cold-Pressed Olive Oil',   'Groceries',   1200.00, 15.00),
(106, 'Cotton Crew T-Shirt',      'Apparel',      700.00, NULL),
(107, 'Running Sneakers',         'Apparel',     3200.00, 20.00),
(108, 'Stainless Water Bottle',   'Home',         850.00,  0.00);

-- Seed Orders across Oct, Nov, Dec 2026
-- Customer 1 has 4 orders; Customer 2 has 4 orders; Customers 3,4,5,6 have 1-2 orders
INSERT INTO dbo.orders VALUES
(1001, 1, '2026-10-05', 'Completed'),
(1002, 1, '2026-10-18', 'Completed'),
(1003, 1, '2026-11-12', 'Completed'),
(1004, 1, '2026-12-03', 'Pending'),    -- unpaid
(1005, 2, '2026-10-09', 'Completed'),
(1006, 2, '2026-11-04', 'Completed'),
(1007, 2, '2026-11-22', 'Completed'),
(1008, 2, '2026-12-10', 'Completed'),
(1009, 3, '2026-11-22', 'Completed'),
(1010, 4, '2026-11-22', 'Pending'),    -- unpaid
(1011, 5, '2026-12-08', 'Completed'),
(1012, 6, '2026-12-14', 'Completed');

-- Seed Order Items
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price) VALUES
(1001, 101, 2, 3500.00), -- 7000
(1001, 104, 2,  950.00), -- 1900
(1002, 102, 1, 1800.00), -- 1800
(1003, 103, 1, 4500.00), -- 4500
(1004, 108, 2,  850.00), -- 1700
(1005, 103, 2, 4500.00), -- 9000
(1006, 107, 1, 3200.00), -- 3200
(1007, 101, 1, 3500.00), -- 3500
(1007, 105, 2, 1200.00), -- 2400
(1008, 107, 2, 3200.00), -- 6400
(1009, 101, 2, 3500.00), -- 7000
(1009, 106, 3,  700.00), -- 2100
(1010, 103, 2, 4500.00), -- 9000
(1011, 102, 2, 1800.00), -- 3600
(1011, 104, 3,  950.00), -- 2850
(1012, 105, 2, 1200.00), -- 2400
(1012, 108, 1,  850.00); --  850

-- Seed Payments (Orders 1004 and 1010 intentionally have NO payment row)
INSERT INTO dbo.payments VALUES
(501, 1001, '2026-10-05', 'UPI',         8900.00),
(502, 1002, '2026-10-18', 'Card',        1800.00),
(503, 1003, '2026-11-12', 'NetBanking',  4500.00),
(504, 1005, '2026-10-09', 'Card',        9000.00),
(505, 1006, '2026-11-04', 'UPI',         3200.00),
(506, 1007, '2026-11-22', 'UPI',         5900.00),
(507, 1008, '2026-12-10', 'Card',        6400.00),
(508, 1009, '2026-11-22', 'UPI',         9100.00),
(509, 1011, '2026-12-08', 'Wallet',      6450.00),
(510, 1012, '2026-12-14', 'UPI',         3250.00);
GO

-- ============================================================================
-- TASK 1: EIGHT REPORTING QUERIES
-- ============================================================================

-- Q1. Top-5 products by revenue
SELECT TOP 5
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity)                  AS units_sold,
    SUM(oi.quantity * oi.unit_price)  AS total_revenue
FROM dbo.order_items oi
INNER JOIN dbo.products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC, p.product_id ASC;

-- Q2. Month-wise sales
SELECT
    FORMAT(o.order_date, 'yyyy-MM')    AS sales_month,
    COUNT(DISTINCT o.order_id)         AS total_orders,
    SUM(oi.quantity)                   AS total_units,
    SUM(oi.quantity * oi.unit_price)   AS monthly_revenue
FROM dbo.orders o
INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY sales_month ASC;

-- Q3. Customers with more than three orders (HAVING)
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(o.order_id)                  AS order_count,
    SUM(oi.quantity * oi.unit_price)   AS lifetime_spend
FROM dbo.customers c
INNER JOIN dbo.orders o       ON c.customer_id = o.customer_id
INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(DISTINCT o.order_id) > 3
ORDER BY order_count DESC;
-- Note: COUNT(DISTINCT o.order_id) ensures line items don't inflate order count.

-- Q4. Average basket value per city
WITH OrderTotals AS (
    SELECT
        o.order_id,
        c.city,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM dbo.orders o
    INNER JOIN dbo.customers c    ON o.customer_id = c.customer_id
    INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
    GROUP BY o.order_id, c.city
)
SELECT
    city,
    COUNT(order_id)                    AS order_count,
    ROUND(AVG(order_total), 2)         AS avg_basket_value
FROM OrderTotals
GROUP BY city
ORDER BY avg_basket_value DESC;

-- Q5. Orders without payment (LEFT JOIN)
SELECT
    o.order_id,
    c.full_name                        AS customer_name,
    o.order_date,
    o.order_status,
    SUM(oi.quantity * oi.unit_price)   AS order_amount
FROM dbo.orders o
INNER JOIN dbo.customers c    ON o.customer_id = c.customer_id
INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
LEFT  JOIN dbo.payments p     ON o.order_id    = p.order_id
WHERE p.payment_id IS NULL
GROUP BY o.order_id, c.full_name, o.order_date, o.order_status
ORDER BY o.order_id;

-- Q6. Customers with no orders
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    c.email
FROM dbo.customers c
LEFT JOIN dbo.orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Q7. Product-category revenue share (%)
WITH CategoryRev AS (
    SELECT
        p.category,
        SUM(oi.quantity * oi.unit_price) AS category_revenue
    FROM dbo.order_items oi
    INNER JOIN dbo.products p ON oi.product_id = p.product_id
    GROUP BY p.category
)
SELECT
    category,
    category_revenue,
    ROUND(100.0 * category_revenue / SUM(category_revenue) OVER (), 2) AS revenue_share_pct
FROM CategoryRev
ORDER BY category_revenue DESC;

-- Q8. Day with the highest sales
SELECT TOP 1 WITH TIES
    o.order_date,
    COUNT(DISTINCT o.order_id)         AS orders_count,
    SUM(oi.quantity * oi.unit_price)   AS daily_revenue
FROM dbo.orders o
INNER JOIN dbo.order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY daily_revenue DESC;
GO

-- ============================================================================
-- TASK 2: STRING, DATE & MATHEMATICAL FUNCTIONS (UPPER, CONCAT, DATEDIFF, FORMAT, ROUND)
-- ============================================================================
DECLARE @AsOfDate DATE = '2026-12-21';

SELECT
    o.order_id,
    CONCAT(
        UPPER(c.full_name),
        ' (', UPPER(c.city), ') - Ordered ',
        FORMAT(o.order_date, 'dd-MMM-yyyy'),
        ' [', DATEDIFF(DAY, o.order_date, @AsOfDate), ' days ago] | Bill: INR ',
        FORMAT(ROUND(SUM(oi.quantity * oi.unit_price), 2), 'N2')
    ) AS customer_friendly_summary
FROM dbo.orders o
INNER JOIN dbo.customers c    ON o.customer_id = c.customer_id
INNER JOIN dbo.order_items oi ON o.order_id    = oi.order_id
GROUP BY o.order_id, c.full_name, c.city, o.order_date
ORDER BY o.order_id;
GO

-- ============================================================================
-- TASK 3: NULL BEHAVIOUR IN COUNT(*), COUNT(column), AND AVG
-- ============================================================================
SELECT
    COUNT(*)                             AS total_products,
    COUNT(discount_pct)                  AS non_null_discounts,
    COUNT(*) - COUNT(discount_pct)       AS null_discounts,
    ROUND(AVG(discount_pct), 2)          AS avg_ignoring_nulls,
    ROUND(AVG(ISNULL(discount_pct, 0)), 2) AS avg_treating_null_as_zero
FROM dbo.products;
GO
