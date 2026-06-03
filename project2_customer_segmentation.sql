SELECT 
	customer_id,
	INITCAP(REGEXP_REPLACE(TRIM(full_name), '\s+', ' ', 'g')) AS full_name,
	LOWER(email) AS email,
	country,
	TO_CHAR(signup_date::DATE, 'FMMonth FMDD, YYYY') AS signup_date,
	EXTRACT(YEAR FROM AGE(CURRENT_DATE, signup_date)) * 12 +
    EXTRACT(MONTH FROM AGE(CURRENT_DATE, signup_date)) AS month_since_signup
FROM customers2
ORDER BY signup_date ASC;

SELECT
	c.customer_id, 
	INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g')) AS full_name, 
	c.country,
	COUNT(t.transaction_id) AS total_orders,
	SUM(t.quantity*p.unit_price) AS total_revenue,
	ROUND(SUM(t.quantity*p.unit_price) / COUNT(t.transaction_id), 2) AS avg_spend_per_order
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY c.customer_id, full_name, c.country
ORDER BY total_revenue;

SELECT
	c.customer_id, 
	INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g')) AS full_name, 
	c.country,
	SUM(t.quantity*p.unit_price) AS total_revenue,
	CASE
		WHEN SUM(t.quantity*p.unit_price) >= 100000 THEN 'VIP'
		WHEN SUM(t.quantity*p.unit_price) >= 50000 THEN 'Regular'
		ELSE 'Occasional'
	END as segment
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY c.customer_id, full_name, c.country
ORDER BY total_revenue DESC;

SELECT
	c.country,
	p.category,
	COUNT(t.transaction_id) AS total_orders,
	SUM(t.quantity*p.unit_price) AS total_revenue
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY c.country, p.category
ORDER BY c.country ASC, total_revenue DESC;

SELECT
	INITCAP(REGEXP_REPLACE(TRIM(c.full_name), '\s+', ' ', 'g')) AS full_name,
	c.country,
	COUNT(t.transaction_id) AS total_orders,
	SUM(t.quantity*p.unit_price) AS total_revenue,
	MAX(t.transaction_date) AS last_order_date
FROM customers2 c
INNER JOIN transactions t ON c.customer_id = t.customer_id
INNER JOIN products p ON t.product_id = p.product_id
GROUP BY full_name, c.country
HAVING MAX(t.transaction_date) < CURRENT_DATE - INTERVAL '6 months'
ORDER BY last_order_date ASC;
