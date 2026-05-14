# Power BI Dashboard Build Guide

This folder documents a reviewable Power BI implementation for the telecom churn and revenue analysis project.

## Data Sources

Use the following CSV outputs:

1. `data/processed/telecom_customers_enriched.csv` as the main customer snapshot table.
2. `reports/executive_kpis.csv` for validation against DAX cards.
3. `reports/churn_by_contract.csv`, `reports/churn_by_region.csv`, and other report extracts for QA comparisons.

## Power Query Steps

1. Import `telecom_customers_enriched.csv`.
2. Confirm numeric types for tenure, charges, usage, tickets, incidents, satisfaction, risk score, and churn flag.
3. Confirm categorical text types for region, city tier, services, contract, payment method, churn reason, and bands.
4. Create dimension reference queries for customer, geography, plan, contract, payment method, risk band, tenure band, and service-quality band.
5. Disable load for staging/reference queries where appropriate and load only curated dimensions and the fact table.

## Report Pages

### 1. Executive Overview

- KPI cards: customers, churned customers, churn rate, MRR, ARPU, average tenure, average satisfaction, and high-risk customers.
- Clustered bar chart: churn rate by contract.
- Map or filled map: MRR and churn rate by region.
- Donut chart: customer mix by internet service.
- Matrix: region by contract with customers, MRR, and churn rate.

### 2. Churn Drivers

- Bar charts for churn rate by contract, payment method, tenure band, satisfaction band, and network quality band.
- Scatter plot with average support tickets on X, satisfaction on Y, customer count as bubble size, and churn rate as color saturation.
- Decomposition tree using churned customers as the analyzed measure.

### 3. Revenue & Product Mix

- MRR and ARPU by internet service, streaming bundle, contract, and city tier.
- Waterfall chart showing MRR contribution by plan category.
- Table of high-MRR segments with above-average churn.

### 4. Service Quality

- Dropped calls, network incidents, support tickets, and satisfaction by region.
- Churn rate by network quality and satisfaction band.
- Top regions with poor quality and high MRR exposure.

### 5. Customer Drill-through

- Customer profile card with customer ID, contract, tenure, plan, MRR, churn status, and risk band.
- Support and quality metrics.
- Churn reason for churned customers.
- Retention priority flag for active high-risk customers.

## Slicers

Recommended slicers include region, city tier, contract, internet service, payment method, tenure band, risk band, satisfaction band, and churn status.

## Validation

After building the model, compare Power BI totals to `reports/executive_kpis.csv`. Customer count, churned customers, churn rate, MRR, and ARPU should match when no filters are applied.
