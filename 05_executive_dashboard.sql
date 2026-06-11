-- ========================
-- 05_EXECUTIVE_DASHBOARD.sql
-- ========================
-- Purpose: Create final dashboard views and summary tables
-- Created: June 2024
-- Description: Executive-level KPIs and metrics for Power BI

-- Create revenue risk summary
CREATE TABLE revenue_risk_summary AS
SELECT
    churn_risk,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue)::numeric, 2) AS revenue_at_risk,
    ROUND(AVG(total_revenue)::numeric, 2) AS avg_customer_value
FROM rfm_scores
GROUP BY churn_risk;

-- View revenue risk
SELECT * FROM revenue_risk_summary;

-- Create cohort analysis tables
CREATE TABLE customer_cohorts AS
SELECT
    customer_unique_id,
    DATE_TRUNC('month', first_purchase_date)::date AS cohort_month
FROM customer_summary;

-- Create cohort retention
CREATE TABLE cohort_retention AS
SELECT
    cc.cohort_month,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
    COUNT(DISTINCT c.customer_unique_id) AS active_customers
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN customer_cohorts cc ON c.customer_unique_id = cc.customer_unique_id
GROUP BY cc.cohort_month, DATE_TRUNC('month', o.order_purchase_timestamp)::date;

-- Create cohort size
CREATE TABLE cohort_size AS
SELECT
    cohort_month,
    COUNT(*) AS cohort_customers
FROM customer_cohorts
GROUP BY cohort_month
ORDER BY cohort_month;

-- Create retention metrics
CREATE TABLE retention_metrics AS
SELECT
    cr.cohort_month,
    cr.order_month,
    (EXTRACT(YEAR FROM age(cr.order_month, cr.cohort_month))*12
     + EXTRACT(MONTH FROM age(cr.order_month, cr.cohort_month))
    ) AS months_since_signup,
    cs.cohort_customers,
    cr.active_customers,
    ROUND((cr.active_customers::numeric / cs.cohort_customers::numeric) * 100, 2) AS retention_rate
FROM cohort_retention cr
JOIN cohort_size cs ON cr.cohort_month = cs.cohort_month;

-- Final Executive Dashboard View
CREATE OR REPLACE VIEW executive_dashboard AS
SELECT
    (SELECT COUNT(*) FROM rfm_scores) AS total_customers,
    (SELECT ROUND(SUM(total_revenue)::numeric, 2) FROM rfm_scores) AS total_revenue,
    (SELECT ROUND(AVG(total_revenue)::numeric, 2) FROM rfm_scores) AS avg_customer_value,
    (SELECT ROUND(AVG(health_score)::numeric, 2) FROM rfm_scores) AS avg_health_score,
    (SELECT COUNT(*) FROM rfm_scores WHERE churn_risk='High Risk') AS high_risk_customers,
    (SELECT COUNT(*) FROM rfm_scores WHERE customer_segment='Champions') AS champion_customers,
    (SELECT ROUND(SUM(total_revenue)::numeric, 2) FROM rfm_scores WHERE churn_risk='High Risk') AS revenue_at_risk;

-- View dashboard metrics
SELECT * FROM executive_dashboard;

-- Segment summary for Power BI
SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue)::numeric, 2) AS segment_revenue,
    ROUND(AVG(total_revenue)::numeric, 2) AS avg_revenue,
    ROUND(SUM(clv)::numeric, 2) AS total_clv
FROM rfm_scores
GROUP BY customer_segment
ORDER BY segment_revenue DESC;