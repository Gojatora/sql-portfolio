-- ============================================================
-- SQL PORTFOLIO PROJECT 1: Sales Performance Summary
-- Analyst : AP
-- Database: PostgreSQL 15
-- Dataset : Retail Orders 2023 (20 orders, 5 products, 3 countries)
-- ============================================================
-- BUSINESS QUESTIONS:
--   Q1. What is the overall business performance?
--   Q2. Which country is driving the most revenue?
--   Q3. Which products are top and underperforming?
--   Q4. Who are the top 5 customers by revenue?
--   Q5. Which month had the highest revenue in 2023?
-- ============================================================


-- ------------------------------------------------------------
-- SCHEMA: Create and load the orders table
-- ------------------------------------------------------------

CREATE TABLE orders (
  order_id      INT,
  customer_name VARCHAR(50),
  country       VARCHAR(50),
  product       VARCHAR(50),
  category      VARCHAR(50),
  quantity      INT,
  unit_price    NUMERIC(10,2),
  order_date    DATE
);

INSERT INTO orders VALUES
  (2001, 'Maria Santos', 'Philippines', 'Laptop Pro',          'Electronics', 2, 58000, '2023-01-05'),
  (2002, 'James Reyes',  'Philippines', 'Wireless Mouse',      'Accessories', 5,   950, '2023-01-18'),
  (2003, 'Ana Cruz',     'Singapore',   'Mechanical Keyboard', 'Accessories', 3,  3200, '2023-02-01'),
  (2004, 'David Lim',    'Singapore',   'Laptop Pro',          'Electronics', 1, 58000, '2023-02-14'),
  (2005, 'Maria Santos', 'Philippines', '4K Monitor',          'Electronics', 1, 18500, '2023-02-28'),
  (2006, 'Carlos Tan',   'Malaysia',    'Wireless Mouse',      'Accessories', 10,  950, '2023-03-10'),
  (2007, 'James Reyes',  'Philippines', 'Headphones',          'Accessories', 2,  4200, '2023-03-22'),
  (2008, 'Priya Nair',   'Malaysia',    'Mechanical Keyboard', 'Accessories', 4,  3200, '2023-04-01'),
  (2009, 'Wei Chen',     'Singapore',   'Laptop Pro',          'Electronics', 3, 58000, '2023-04-15'),
  (2010, 'Carlos Tan',   'Malaysia',    '4K Monitor',          'Electronics', 2, 18500, '2023-05-03'),
  (2011, 'Priya Nair',   'Malaysia',    'Laptop Pro',          'Electronics', 1, 58000, '2023-05-20'),
  (2012, 'Wei Chen',     'Singapore',   'Headphones',          'Accessories', 5,  4200, '2023-06-08'),
  (2013, 'Maria Santos', 'Philippines', 'Mechanical Keyboard', 'Accessories', 2,  3200, '2023-06-25'),
  (2014, 'David Lim',    'Singapore',   '4K Monitor',          'Electronics', 1, 18500, '2023-07-14'),
  (2015, 'James Reyes',  'Philippines', 'Laptop Pro',          'Electronics', 1, 58000, '2023-07-30'),
  (2016, 'Ana Cruz',     'Singapore',   'Wireless Mouse',      'Accessories', 8,   950, '2023-08-12'),
  (2017, 'Carlos Tan',   'Malaysia',    'Headphones',          'Accessories', 3,  4200, '2023-09-05'),
  (2018, 'Priya Nair',   'Malaysia',    'Mechanical Keyboard', 'Accessories', 6,  3200, '2023-10-18'),
  (2019, 'Wei Chen',     'Singapore',   'Laptop Pro',          'Electronics', 2, 58000, '2023-11-11'),
  (2020, 'Maria Santos', 'Philippines', 'Headphones',          'Accessories', 4,  4200, '2023-12-24');


-- ============================================================
-- Q1: OVERALL BUSINESS PERFORMANCE
-- KPI summary: total orders, total revenue, average order value
-- ============================================================

SELECT
  COUNT(order_id)                            AS total_orders,
  ROUND(SUM(quantity * unit_price), 2)       AS total_revenue,
  ROUND(AVG(quantity * unit_price), 2)       AS average_revenue_per_order
FROM orders;

-- Finding: 20 orders | ₱782,650 total revenue | ₱39,132.50 avg order value


-- ============================================================
-- Q2: REVENUE BY COUNTRY
-- Total revenue and percentage share per country
-- ============================================================

SELECT
  country,
  ROUND(SUM(quantity * unit_price), 2)                                          AS total_revenue,
  ROUND(SUM(quantity * unit_price)
    / (SELECT SUM(quantity * unit_price) FROM orders) * 100, 2)                 AS revenue_percentage
FROM orders
GROUP BY country
ORDER BY total_revenue DESC;

-- Finding: Singapore leads at 51.71%, Philippines 29.24%, Malaysia 19.05%
-- Singapore alone drives over half of total business revenue


-- ============================================================
-- Q3: PRODUCT PERFORMANCE
-- Revenue, units sold, and average price per product
-- ============================================================

SELECT
  product,
  category,
  ROUND(SUM(quantity * unit_price), 2)       AS total_revenue,
  SUM(quantity)                              AS total_units_sold,
  ROUND(AVG(unit_price), 2)                  AS average_unit_price
FROM orders
GROUP BY product, category
ORDER BY total_revenue DESC;

-- Finding: Laptop Pro dominates at ₱580,000 (74% of revenue) with only 10 units sold
-- Wireless Mouse has the highest volume (23 units) but lowest revenue (₱21,850)
-- Electronics category outperforms Accessories despite having fewer products


-- ============================================================
-- Q4: TOP 5 CUSTOMERS BY REVENUE
-- Ranked by total revenue, includes order count and country
-- ============================================================

SELECT
  customer_name,
  country,
  COUNT(order_id)                            AS total_orders,
  ROUND(SUM(quantity * unit_price), 2)       AS total_revenue
FROM orders
GROUP BY customer_name, country
ORDER BY total_revenue DESC
LIMIT 5;

-- Finding: Wei Chen (SG) is #1 at ₱311,000 — nearly 2x #2 Maria Santos (₱157,700)
-- Wei Chen placed only 3 orders — highest average order value among all customers
-- Top 5 customers account for 100% of revenue (only 5 unique customers in dataset)


-- ============================================================
-- Q5: MONTHLY REVENUE TREND
-- Revenue and order count per month, sorted chronologically
-- ============================================================

SELECT
  EXTRACT(MONTH FROM order_date)             AS month,
  ROUND(SUM(quantity * unit_price), 2)       AS total_revenue,
  COUNT(order_id)                            AS total_orders
FROM orders
GROUP BY month
ORDER BY month;

-- Finding: April (Month 4) is peak month at ₱186,800 — driven by Wei Chen's bulk Laptop Pro order
-- November (Month 11) is second at ₱116,000
-- Aug, Sep, Dec are weakest months — 1 order each, no Electronics purchases
-- Revenue spikes correlate with Laptop Pro orders, not order volume


-- ============================================================
-- END OF PROJECT 1
-- ============================================================
