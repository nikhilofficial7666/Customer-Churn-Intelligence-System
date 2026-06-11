-- ========================
-- 04_CHURN_ANALYSIS.sql
-- ========================
-- Purpose: Calculate churn risk and customer health metrics
-- Created: June 2024
-- Description: Assess customer churn probability and health scores

-- Add churn risk classification
ALTER TABLE rfm_scores 
ADD COLUMN churn_risk TEXT;

UPDATE rfm_scores
SET churn_risk =
    CASE
        WHEN days_since_last_purchase <= 30 THEN 'Low Risk'
        WHEN days_since_last_purchase BETWEEN 31 AND 90 THEN 'Medium Risk'
        ELSE 'High Risk'
    END;

-- Churn risk distribution
SELECT 
    churn_risk, 
    COUNT(*) AS customer_count
FROM rfm_scores
GROUP BY churn_risk
ORDER BY customer_count DESC;

-- Revenue at risk
SELECT
    churn_risk,
    COUNT(*) AS customers,
    ROUND(SUM(total_revenue)::numeric, 2) AS revenue_at_risk,
    ROUND(AVG(total_revenue)::numeric, 2) AS avg_customer_value
FROM rfm_scores
GROUP BY churn_risk
ORDER BY revenue_at_risk DESC;

-- High risk customers (top 20)
SELECT
    customer_unique_id,
    total_revenue,
    customer_segment,
    churn_risk
FROM rfm_scores
WHERE churn_risk = 'High Risk'
ORDER BY total_revenue DESC
LIMIT 20;

-- Add health score
ALTER TABLE rfm_scores 
ADD COLUMN health_score NUMERIC(5,2);

UPDATE rfm_scores
SET health_score =
    ((r_score * 0.40) + (f_score * 0.30) + (m_score * 0.30)) * 20;

-- Add CLV (Customer Lifetime Value)
ALTER TABLE rfm_scores 
ADD COLUMN clv NUMERIC(12,2);

UPDATE rfm_scores
SET clv = total_revenue * total_orders;

-- CLV segmentation
ALTER TABLE rfm_scores 
ADD COLUMN clv_segment TEXT;

UPDATE rfm_scores
SET clv_segment =
    CASE
        WHEN clv >= 1000 THEN 'VIP'
        WHEN clv >= 500 THEN 'High Value'
        WHEN clv >= 200 THEN 'Medium Value'
        ELSE 'Low Value'
    END;

-- CLV segment analysis
SELECT
    clv_segment,
    COUNT(*) AS customers,
    ROUND(SUM(clv)::numeric, 2) AS total_clv,
    ROUND(AVG(clv)::numeric, 2) AS avg_clv
FROM rfm_scores
GROUP BY clv_segment
ORDER BY total_clv DESC;