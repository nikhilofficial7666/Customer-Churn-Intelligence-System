-- ========================
-- 02_CUSTOMER_SUMMARY.sql
-- ========================
-- Purpose: Create customer summary table with key metrics
-- Created: June 2024
-- Description: Calculate total orders, revenue, purchase dates for each customer

CREATE TABLE customer_summary AS
SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders,
    SUM(p.payment_value) AS total_revenue,
    MIN(o.order_purchase_timestamp) AS first_purchase_date,
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    EXTRACT(DAY FROM (DATE '2018-11-17' - MAX(o.order_purchase_timestamp))) 
        AS days_since_last_purchase
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id;

-- Verify customer summary creation
SELECT COUNT(*) FROM customer_summary;

-- Check data quality
SELECT * FROM customer_summary LIMIT 5;

-- Check recency metrics
SELECT 
    MIN(days_since_last_purchase) AS min_days,
    MAX(days_since_last_purchase) AS max_days,
    AVG(days_since_last_purchase) AS avg_days
FROM customer_summary;