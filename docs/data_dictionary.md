# Telecom Dataset Data Dictionary

The dataset is synthetic and uses one row per customer account.

| Column | Type | Description |
| --- | --- | --- |
| customer_id | string | Unique customer identifier. |
| gender | string | Customer gender category used for demographic slicing. |
| senior_citizen | integer | `1` if the customer is a senior citizen, otherwise `0`. |
| partner | string | Whether the customer has a partner. |
| dependents | string | Whether the customer has dependents. |
| region | string | Operating region for the account. |
| city_tier | string | Market tier of the customer's city. |
| tenure_months | integer | Number of months since activation. |
| phone_service | string | Whether the customer has mobile or fixed phone service. |
| multiple_lines | string | Whether the customer has multiple lines. |
| internet_service | string | Internet access technology: DSL, Fiber, 5G Home, or None. |
| online_security | string | Whether the customer subscribes to online security. |
| streaming_tv | string | Whether the customer subscribes to streaming TV. |
| streaming_movies | string | Whether the customer subscribes to streaming movies. |
| contract | string | Month-to-month, one-year, or two-year contract. |
| paperless_billing | string | Whether the customer uses paperless billing. |
| payment_method | string | Payment method used for monthly billing. |
| monthly_charges | decimal | Monthly recurring charge in USD. |
| total_charges | decimal | Estimated lifetime customer charges in USD. |
| data_usage_gb | decimal | Monthly data usage in gigabytes. |
| dropped_calls | integer | Dropped calls in the latest month. |
| support_tickets | integer | Support tickets in the latest quarter. |
| network_incidents | integer | Network incidents observed in the latest quarter. |
| satisfaction_score | integer | Customer satisfaction score from 1 to 10. |
| churn | string | `Yes` if the customer churned, otherwise `No`. |
| churn_reason | string | Synthetic primary churn reason, populated for churned customers. |

## Modeling Assumptions

- `monthly_charges` approximates MRR at customer grain.
- `total_charges` is calculated from monthly charge and tenure with small random variation.
- Churn probability is intentionally influenced by contract type, satisfaction, support tickets, network incidents, and dropped calls.
- The dataset is suitable for portfolio analytics, not individual-level production scoring.
