-- ========================
-- 01_DATA_EXPLORATION.sql
-- ========================
-- Purpose: Initial data exploration and setup
-- Created: June 2024
-- Description: Check tables, row counts, data validity

-- Check all tables in database
SELECT table_name
FROM information_schema.tables
WHERE table_schema='public';

-- Count records in each table
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'products', COUNT(*) FROM products;

-- Sample data from each table
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM payments;
SELECT COUNT(*) FROM products;

-- Join test - verify relationships
SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
LIMIT 10;