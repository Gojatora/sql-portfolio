-- ============================================================
-- SQL PORTFOLIO PROJECT 2: Customer Segmentation Analysis
-- Analyst : AP
-- Database: PostgreSQL 15
-- GitHub  : https://github.com/Gojatora/sql-portfolio
-- ============================================================
-- BUSINESS QUESTIONS:
--   Q1. Who are the customers and where are they from?
--   Q2. What is each customer's total spending and order frequency?
--   Q3. How do customers segment by spending level?
--   Q4. Which product categories are most popular per country?
--   Q5. Which customers haven't ordered in the last 6 months?
-- ============================================================


-- ------------------------------------------------------------
-- SCHEMA: Create and load all three tables
-- ------------------------------------------------------------

CREATE TABLE customers2 (
  customer_id   INT,
  full_name     VARCHAR(100),
  email         VARCHAR(100),
  country       VARCHAR(50),
  signup_date   DATE
);

CREATE TABLE products (
  product_id    INT,
  product_name  VARCHAR(100),
  category      VARCHAR(50),
  unit_price    NUMERIC(10,2)
);

CREATE TABLE transactions (
  transaction_id   INT,
  customer_id      INT,
  product_id       INT,
  quantity         INT,
  transaction_date DATE
);

INSERT INTO customers2 VALUES
  (1,  'maria santos', 'maria.santos@email.com', 'Philippines', '2022-01-15'),
  (2,  'WEI CHEN',     'wei.chen@email.com',     'Singapore',   '2022-02-20'),
  (3,  'james reyes',  'james.reyes@email.com',  'Philippines', '2022-03-10'),
  (4,  'PRIYA NAIR',   'priya.nair@email.com',   'Malaysia',    '2022-04-05'),
  (5,  'david lim',    'david.lim@email.com',    'Singapore',   '2022-05-18'),
  (6,  'ana cruz',     'ana.cruz@email.com',     'Philippines', '2022-06-22'),
  (7,  'carlos tan',   'carlos.tan@email.com',   'Malaysia',    '2022-07-30'),
  (8,  'rachel lee',   'rachel.lee@email.com',   'Singapore',   '2022-08-14'),
  (9,  'miguel reyes', 'miguel.reyes@email.com', 'Philippines', '2022-09-01'),
  (10, 'FATIMA ALI',   'fatima.ali@email.com',   'Malaysia',    '2022-10-25');

INSERT INTO products VALUES
  (101, 'Laptop Pro',          'Electronics', 58000),
  (102, 'Wireless Mouse',      'Accessories',   950),
  (103, 'Mechanical Keyboard', 'Accessories',  3200),
  (104, '4K Monitor',          'Electronics', 18500),
  (105, 'Headphones',          'Accessories',  4200),
  (106, 'Webcam HD',           'Accessories',  2800),
  (107, 'Standing Desk',       'Furniture',   12000),
  (108, 'Ergonomic Chair',     'Furniture',   18000),
  (109, 'USB Hub',             'Accessories',  1500),
  (110, 'External SSD',        'Electronics',  6500);

INSERT INTO transactions VALUES
  (1001, 1,  101, 1, '2023-01-10'),
  (1002, 1,  104, 1, '2023-02-14'),
  (1003, 2,  101, 2, '2023-01-20'),
  (1004, 2,  105, 3, '2023-03-05'),
  (1005, 3,  102, 5, '2023-02-18'),
  (1006, 3,  103, 2, '2023-04-22'),
  (1007, 4,  108, 1, '2023-03-15'),
  (1008, 4,  107, 1, '2023-05-10'),
  (1009, 5,  101, 1, '2023-04-08'),
  (1010, 5,  110, 2, '2023-06-20'),
  (1011, 6,  102, 3, '2023-05-15'),
  (1012, 6,  109, 4, '2023-07-22'),
  (1013, 7,  103, 2, '2023-06-10'),
  (1014, 7,  106, 1, '2023-08-05'),
  (1015, 8,  101, 1, '2023-07-18'),
  (1016, 8,  108, 1, '2023-09-12'),
  (1017, 9,  104, 1, '2023-08-25'),
  (1018, 9,  105, 2, '2023-10-15'),
  (1019, 10, 107, 1, '2023-09-20'),
  (1020, 10, 101, 1, '2023-11-08'),
  (1021, 1,  105, 2, '2023-10-30'),
  (1022, 2,  110, 1, '2023-11-15'),
  (1023, 3,  108, 1, '2023-12-01'),
  (1024, 4,  101, 1, '2023-12-20'),
  (1025, 5,  103, 3, '2024-01-10'),
  (1026, 6,  101, 1, '2024-02-05'),
  (1027, 7,  104, 1, '2024-03-18'),
  (1028, 8,  102, 4, '2024-04-22'),
  (1029, 9,  106, 2, '2024-05-10'),
  (1030, 10, 103, 2, '2024-06-15');


-- ============================================================
-- Q1: CUSTOMER OVERVIEW
-- Clean customer list with signup details and months active
-- ============================================================

SELECT
  customer_id,
  INITCAP(REGEXP_REPLACE(TRIM(full_name), '\s+', ' ', 'g'))    AS full_name,
  LOWER(email)                                                  AS email,
  country,
  TO_CHAR(signup_date::DATE, 'FMMonth FMDD, YYYY')             AS signup_date,
  EXTRACT(YEAR  FROM AGE(CURRENT_DATE, signup_date)) * 12 +
  EXTRACT(MONTH FROM AGE(CURRENT_DATE, signup_date))            AS months_since_signup
FROM customers2
ORDER BY signup_date ASC;

-- Finding: All 10 customers signed up between Jan–Oct 2022 (43–52 months ago)
-- Names cleaned from inconsistent casing (all caps, all lowercase)


-- ============================================================
-- Q2: CUSTOMER SPENDING SUMMARY
-- Three-table JOIN: customers2 + transactions + products
-- ============================================================

SELECT
  c.customer_id,
  INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g'))  AS full_name,
  c.country,
  COUNT(t.transaction_id)                                       AS total_orders,
  SUM(t.quantity * p.unit_price)                                AS total_revenue,
  ROUND(SUM(t.quantity * p.unit_price) /
        COUNT(t.transaction_id), 2)                             AS avg_spend_per_order
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p     ON t.product_id  = p.product_id
GROUP BY c.customer_id, c.full_name, c.country
ORDER BY total_revenue DESC;

-- Finding: Wei Chen (SG) is top customer at ₱135,100 — nearly 5x bottom customer
-- All customers placed exactly 3 orders — spending differences driven by product choice


-- ============================================================
-- Q3: CUSTOMER SEGMENTATION
-- CASE WHEN applied to aggregated spending
-- ============================================================

SELECT
  c.customer_id,
  INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g'))  AS full_name,
  c.country,
  SUM(t.quantity * p.unit_price)                                AS total_revenue,
  CASE
    WHEN SUM(t.quantity * p.unit_price) >= 100000 THEN 'VIP'
    WHEN SUM(t.quantity * p.unit_price) >=  50000 THEN 'Regular'
    ELSE 'Occasional'
  END                                                           AS segment
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p     ON t.product_id  = p.product_id
GROUP BY c.customer_id, c.full_name, c.country
ORDER BY total_revenue DESC;

-- Finding: 1 VIP, 6 Regular, 3 Occasional
-- Heavy revenue concentration at the top — Wei Chen alone is the only VIP


-- ============================================================
-- Q4: CATEGORY POPULARITY BY COUNTRY
-- Multi-column GROUP BY across three tables
-- ============================================================

SELECT
  c.country,
  p.category,
  COUNT(t.transaction_id)        AS total_orders,
  SUM(t.quantity * p.unit_price) AS total_revenue
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p     ON t.product_id  = p.product_id
GROUP BY c.country, p.category
ORDER BY c.country ASC, total_revenue DESC;

-- Finding: Electronics dominates revenue in every country
-- Philippines has highest Accessories order volume (7) but low revenue
-- Singapore Electronics alone = ₱251,500 — strongest category-country combination


-- ============================================================
-- Q5: POTENTIAL CHURNERS
-- Customers with no orders in the last 6 months
-- ============================================================

SELECT
  INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g'))  AS full_name,
  c.country,
  COUNT(t.transaction_id)                                       AS total_orders,
  SUM(t.quantity * p.unit_price)                                AS total_revenue,
  MAX(t.transaction_date)                                       AS last_order_date
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p     ON t.product_id  = p.product_id
GROUP BY c.full_name, c.country
HAVING MAX(t.transaction_date) < CURRENT_DATE - INTERVAL '6 months'
ORDER BY last_order_date ASC;

-- Finding: 9 out of 10 customers haven't ordered in 6+ months — serious retention risk
-- Maria Santos is most at-risk (last order Oct 2023)
-- Wei Chen (VIP, ₱135,100 lifetime value) last ordered Nov 2023 — highest priority re-engagement


-- ============================================================
-- END OF PROJECT 2
-- ============================================================
