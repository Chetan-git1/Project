# Power BI Data Model

## Recommended Star Schema

Use `telecom_customers_enriched` as the source table and split it into these tables in Power Query.

## Fact Table

### FactCustomerSnapshot

Grain: one customer account snapshot.

Columns:

- customer_id
- geography_key
- plan_key
- tenure_months
- tenure_band
- payment_method
- paperless_billing
- monthly_charges
- total_charges
- mrr
- arpu
- estimated_clv
- data_usage_gb
- usage_band
- dropped_calls
- support_tickets
- network_incidents
- network_quality_band
- satisfaction_score
- satisfaction_band
- churn
- is_churned
- churn_reason
- risk_score
- risk_band

## Dimension Tables

### DimCustomer

- customer_id
- gender
- senior_citizen
- partner
- dependents

### DimGeography

- geography_key
- region
- city_tier

### DimPlan

- plan_key
- phone_service
- multiple_lines
- internet_service
- online_security
- streaming_tv
- streaming_movies
- contract

### DimPaymentMethod

- payment_method

### DimRiskBand

- risk_band
- risk_sort_order

### DimTenureBand

- tenure_band
- tenure_sort_order

## Relationships

| From | To | Cardinality | Filter Direction |
| --- | --- | --- | --- |
| DimCustomer[customer_id] | FactCustomerSnapshot[customer_id] | One-to-many | Single |
| DimGeography[geography_key] | FactCustomerSnapshot[geography_key] | One-to-many | Single |
| DimPlan[plan_key] | FactCustomerSnapshot[plan_key] | One-to-many | Single |
| DimPaymentMethod[payment_method] | FactCustomerSnapshot[payment_method] | One-to-many | Single |
| DimRiskBand[risk_band] | FactCustomerSnapshot[risk_band] | One-to-many | Single |
| DimTenureBand[tenure_band] | FactCustomerSnapshot[tenure_band] | One-to-many | Single |

## Sort Orders

Create sort-order columns for bands so visuals display in business order:

- Tenure: 0-6 months, 7-12 months, 13-24 months, 25-48 months, 49+ months.
- Risk: Low, Medium, High, Critical.
- Satisfaction: Low, Medium, High.
- Network quality: Good, Watch, Poor.
