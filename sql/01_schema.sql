-- Telecom analytics schema for PostgreSQL-compatible warehouses.
-- Load data/raw/telecom_customers.csv into stg_telecom_customers first.

DROP TABLE IF EXISTS fact_customer_monthly_snapshot;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_plan;
DROP TABLE IF EXISTS dim_geography;
DROP TABLE IF EXISTS stg_telecom_customers;

CREATE TABLE stg_telecom_customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(20),
    senior_citizen INTEGER,
    partner VARCHAR(5),
    dependents VARCHAR(5),
    region VARCHAR(50),
    city_tier VARCHAR(20),
    tenure_months INTEGER,
    phone_service VARCHAR(5),
    multiple_lines VARCHAR(5),
    internet_service VARCHAR(30),
    online_security VARCHAR(5),
    streaming_tv VARCHAR(5),
    streaming_movies VARCHAR(5),
    contract VARCHAR(30),
    paperless_billing VARCHAR(5),
    payment_method VARCHAR(50),
    monthly_charges NUMERIC(10, 2),
    total_charges NUMERIC(12, 2),
    data_usage_gb NUMERIC(10, 2),
    dropped_calls INTEGER,
    support_tickets INTEGER,
    network_incidents INTEGER,
    satisfaction_score INTEGER,
    churn VARCHAR(5),
    churn_reason VARCHAR(100)
);

CREATE TABLE dim_customer AS
SELECT
    customer_id,
    gender,
    senior_citizen,
    partner,
    dependents
FROM stg_telecom_customers;

ALTER TABLE dim_customer ADD PRIMARY KEY (customer_id);

CREATE TABLE dim_geography AS
SELECT
    DENSE_RANK() OVER (ORDER BY region, city_tier) AS geography_key,
    region,
    city_tier
FROM stg_telecom_customers
GROUP BY region, city_tier;

ALTER TABLE dim_geography ADD PRIMARY KEY (geography_key);

CREATE TABLE dim_plan AS
SELECT
    DENSE_RANK() OVER (
        ORDER BY phone_service, multiple_lines, internet_service, online_security, streaming_tv, streaming_movies, contract
    ) AS plan_key,
    phone_service,
    multiple_lines,
    internet_service,
    online_security,
    streaming_tv,
    streaming_movies,
    contract
FROM stg_telecom_customers
GROUP BY phone_service, multiple_lines, internet_service, online_security, streaming_tv, streaming_movies, contract;

ALTER TABLE dim_plan ADD PRIMARY KEY (plan_key);

CREATE TABLE fact_customer_monthly_snapshot AS
SELECT
    s.customer_id,
    g.geography_key,
    p.plan_key,
    s.tenure_months,
    s.paperless_billing,
    s.payment_method,
    s.monthly_charges AS mrr,
    s.total_charges,
    s.data_usage_gb,
    s.dropped_calls,
    s.support_tickets,
    s.network_incidents,
    s.satisfaction_score,
    CASE WHEN s.churn = 'Yes' THEN 1 ELSE 0 END AS churn_flag,
    s.churn_reason
FROM stg_telecom_customers s
JOIN dim_geography g
    ON s.region = g.region
   AND s.city_tier = g.city_tier
JOIN dim_plan p
    ON s.phone_service = p.phone_service
   AND s.multiple_lines = p.multiple_lines
   AND s.internet_service = p.internet_service
   AND s.online_security = p.online_security
   AND s.streaming_tv = p.streaming_tv
   AND s.streaming_movies = p.streaming_movies
   AND s.contract = p.contract;

ALTER TABLE fact_customer_monthly_snapshot
    ADD CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
    ADD CONSTRAINT fk_fact_geography FOREIGN KEY (geography_key) REFERENCES dim_geography(geography_key),
    ADD CONSTRAINT fk_fact_plan FOREIGN KEY (plan_key) REFERENCES dim_plan(plan_key);
