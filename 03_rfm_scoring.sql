-- ========================
-- 03_RFM_SCORING.sql
-- ========================
-- Purpose: Create RFM scoring model and customer segmentation
-- Created: June 2024
-- Description: Calculate Recency, Frequency, Monetary scores and segment customers

-- Create RFM scores table
CREATE TABLE rfm_scores AS
SELECT
    customer_unique_id,
    days_since_last_purchase,
    total_orders,
    total_revenue,

    -- R Score (Recency) - Lower days = Higher score
    NTILE(5) OVER (ORDER BY days_since_last_purchase ASC) AS r_score,

    -- F Score (Frequency) - More orders = Higher score
    NTILE(5) OVER (ORDER BY total_orders DESC) AS f_score,

    -- M Score (Monetary) - Higher revenue = Higher score
    NTILE(5) OVER (ORDER BY total_revenue DESC) AS m_score

FROM customer_summary;

-- Verify RFM table
SELECT COUNT(*) FROM rfm_scores;
SELECT * FROM rfm_scores LIMIT 10;

-- Add RFM composite score
ALTER TABLE rfm_scores 
ADD COLUMN rfm_score TEXT;

UPDATE rfm_scores
SET rfm_score = 
    r_score::TEXT || f_score::TEXT || m_score::TEXT;

-- Add customer segmentation
ALTER TABLE rfm_scores 
ADD COLUMN customer_segment TEXT;

UPDATE rfm_scores
SET customer_segment =
    CASE
        WHEN r_score = 5 AND f_score >= 4 THEN 'Champions'
        WHEN r_score >= 4 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 3 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        ELSE 'Lost Customers'
    END;

-- View segment distribution
SELECT
    customer_segment,
    COUNT(*) AS customers,
    ROUND(SUM(total_revenue)::numeric, 2) AS segment_revenue
FROM rfm_scores
GROUP BY customer_segment
ORDER BY customers DESC;