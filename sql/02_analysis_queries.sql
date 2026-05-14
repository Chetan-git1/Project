-- Telecom business analysis queries.

-- 1. Executive KPIs
SELECT
    COUNT(DISTINCT customer_id) AS customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(SUM(churn_flag)::NUMERIC / COUNT(DISTINCT customer_id), 4) AS churn_rate,
    ROUND(SUM(mrr), 2) AS monthly_recurring_revenue,
    ROUND(AVG(mrr), 2) AS arpu,
    ROUND(AVG(tenure_months), 2) AS average_tenure_months,
    ROUND(AVG(satisfaction_score), 2) AS average_satisfaction
FROM fact_customer_monthly_snapshot;

-- 2. Churn by contract type
SELECT
    p.contract,
    COUNT(*) AS customers,
    SUM(f.churn_flag) AS churned_customers,
    ROUND(SUM(f.churn_flag)::NUMERIC / COUNT(*), 4) AS churn_rate,
    ROUND(SUM(f.mrr), 2) AS mrr
FROM fact_customer_monthly_snapshot f
JOIN dim_plan p ON f.plan_key = p.plan_key
GROUP BY p.contract
ORDER BY churn_rate DESC;

-- 3. Churn and revenue by region
SELECT
    g.region,
    COUNT(*) AS customers,
    SUM(f.churn_flag) AS churned_customers,
    ROUND(SUM(f.churn_flag)::NUMERIC / COUNT(*), 4) AS churn_rate,
    ROUND(SUM(f.mrr), 2) AS mrr,
    ROUND(AVG(f.satisfaction_score), 2) AS average_satisfaction
FROM fact_customer_monthly_snapshot f
JOIN dim_geography g ON f.geography_key = g.geography_key
GROUP BY g.region
ORDER BY churn_rate DESC, mrr DESC;

-- 4. Tenure band diagnostics
WITH tenure_bands AS (
    SELECT
        CASE
            WHEN tenure_months <= 6 THEN '0-6 months'
            WHEN tenure_months <= 12 THEN '7-12 months'
            WHEN tenure_months <= 24 THEN '13-24 months'
            WHEN tenure_months <= 48 THEN '25-48 months'
            ELSE '49+ months'
        END AS tenure_band,
        churn_flag,
        mrr,
        support_tickets,
        network_incidents
    FROM fact_customer_monthly_snapshot
)
SELECT
    tenure_band,
    COUNT(*) AS customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(SUM(churn_flag)::NUMERIC / COUNT(*), 4) AS churn_rate,
    ROUND(AVG(mrr), 2) AS arpu,
    ROUND(AVG(support_tickets), 2) AS average_support_tickets,
    ROUND(AVG(network_incidents), 2) AS average_network_incidents
FROM tenure_bands
GROUP BY tenure_band
ORDER BY MIN(CASE tenure_band
    WHEN '0-6 months' THEN 1
    WHEN '7-12 months' THEN 2
    WHEN '13-24 months' THEN 3
    WHEN '25-48 months' THEN 4
    ELSE 5
END);

-- 5. Service quality impact on churn
SELECT
    CASE
        WHEN dropped_calls + network_incidents <= 2 THEN 'Good'
        WHEN dropped_calls + network_incidents <= 5 THEN 'Watch'
        ELSE 'Poor'
    END AS network_quality_band,
    COUNT(*) AS customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(SUM(churn_flag)::NUMERIC / COUNT(*), 4) AS churn_rate,
    ROUND(AVG(satisfaction_score), 2) AS average_satisfaction,
    ROUND(AVG(support_tickets), 2) AS average_support_tickets
FROM fact_customer_monthly_snapshot
GROUP BY network_quality_band
ORDER BY churn_rate DESC;

-- 6. Payment method churn exposure
SELECT
    payment_method,
    COUNT(*) AS customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(SUM(churn_flag)::NUMERIC / COUNT(*), 4) AS churn_rate,
    ROUND(SUM(mrr), 2) AS mrr_at_risk
FROM fact_customer_monthly_snapshot
GROUP BY payment_method
ORDER BY churn_rate DESC, mrr_at_risk DESC;

-- 7. Rule-based high-risk customer list for retention outreach
SELECT
    f.customer_id,
    g.region,
    p.contract,
    p.internet_service,
    f.mrr,
    f.tenure_months,
    f.support_tickets,
    f.network_incidents,
    f.dropped_calls,
    f.satisfaction_score,
    (
        CASE WHEN p.contract = 'Month-to-month' THEN 25 ELSE 0 END
        + CASE WHEN f.satisfaction_score <= 5 THEN 25 ELSE 0 END
        + CASE WHEN f.support_tickets >= 3 THEN 20 ELSE 0 END
        + CASE WHEN f.network_incidents >= 3 THEN 15 ELSE 0 END
        + CASE WHEN f.dropped_calls >= 4 THEN 10 ELSE 0 END
        + CASE WHEN f.tenure_months <= 12 THEN 5 ELSE 0 END
    ) AS churn_risk_score
FROM fact_customer_monthly_snapshot f
JOIN dim_geography g ON f.geography_key = g.geography_key
JOIN dim_plan p ON f.plan_key = p.plan_key
WHERE f.churn_flag = 0
ORDER BY churn_risk_score DESC, f.mrr DESC
LIMIT 50;
