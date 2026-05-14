"""Pandas analysis pipeline for the telecom churn and revenue project.

The script intentionally avoids notebook-only logic so the project can be
validated from the command line and scheduled as a repeatable batch job.
"""

from __future__ import annotations

from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW_FILE = ROOT / "data" / "raw" / "telecom_customers.csv"
PROCESSED_DIR = ROOT / "data" / "processed"
REPORTS_DIR = ROOT / "reports"

REQUIRED_COLUMNS = {
    "customer_id",
    "gender",
    "senior_citizen",
    "partner",
    "dependents",
    "region",
    "city_tier",
    "tenure_months",
    "phone_service",
    "multiple_lines",
    "internet_service",
    "online_security",
    "streaming_tv",
    "streaming_movies",
    "contract",
    "paperless_billing",
    "payment_method",
    "monthly_charges",
    "total_charges",
    "data_usage_gb",
    "dropped_calls",
    "support_tickets",
    "network_incidents",
    "satisfaction_score",
    "churn",
    "churn_reason",
}


def load_data(path: Path = RAW_FILE) -> pd.DataFrame:
    """Load the source CSV and validate the project contract."""
    if not path.exists():
        raise FileNotFoundError(f"Missing source file: {path}")

    df = pd.read_csv(path)
    missing = REQUIRED_COLUMNS.difference(df.columns)
    if missing:
        raise ValueError(f"Missing required columns: {sorted(missing)}")

    return df


def add_features(df: pd.DataFrame) -> pd.DataFrame:
    """Create reusable analytical features for churn and revenue analysis."""
    enriched = df.copy()
    enriched["is_churned"] = enriched["churn"].eq("Yes").astype(int)
    enriched["mrr"] = enriched["monthly_charges"]
    enriched["arpu"] = enriched["monthly_charges"]
    enriched["estimated_clv"] = enriched["monthly_charges"] * enriched["tenure_months"].clip(lower=1)

    enriched["tenure_band"] = pd.cut(
        enriched["tenure_months"],
        bins=[-1, 6, 12, 24, 48, float("inf")],
        labels=["0-6 months", "7-12 months", "13-24 months", "25-48 months", "49+ months"],
    )
    enriched["usage_band"] = pd.cut(
        enriched["data_usage_gb"],
        bins=[-1, 50, 150, 300, float("inf")],
        labels=["Low", "Medium", "High", "Very High"],
    )
    enriched["satisfaction_band"] = pd.cut(
        enriched["satisfaction_score"],
        bins=[0, 4, 7, 10],
        labels=["Low", "Medium", "High"],
    )
    enriched["network_quality_band"] = pd.cut(
        enriched["dropped_calls"] + enriched["network_incidents"],
        bins=[-1, 2, 5, float("inf")],
        labels=["Good", "Watch", "Poor"],
    )

    enriched["risk_score"] = (
        enriched["contract"].eq("Month-to-month").astype(int) * 25
        + enriched["satisfaction_score"].le(5).astype(int) * 25
        + enriched["support_tickets"].ge(3).astype(int) * 20
        + enriched["network_incidents"].ge(3).astype(int) * 15
        + enriched["dropped_calls"].ge(4).astype(int) * 10
        + enriched["tenure_months"].le(12).astype(int) * 5
    )
    enriched["risk_band"] = pd.cut(
        enriched["risk_score"],
        bins=[-1, 24, 49, 74, 100],
        labels=["Low", "Medium", "High", "Critical"],
    )
    return enriched


def summarize_overall(df: pd.DataFrame) -> pd.DataFrame:
    """Calculate one-row executive KPI summary."""
    customers = len(df)
    churned = int(df["is_churned"].sum())
    summary = {
        "customers": customers,
        "churned_customers": churned,
        "churn_rate": churned / customers if customers else 0,
        "mrr": df["mrr"].sum(),
        "arpu": df["arpu"].mean(),
        "average_tenure_months": df["tenure_months"].mean(),
        "average_satisfaction": df["satisfaction_score"].mean(),
        "average_support_tickets": df["support_tickets"].mean(),
        "high_risk_customers": int(df["risk_band"].isin(["High", "Critical"]).sum()),
    }
    return pd.DataFrame([summary]).round(4)


def segment_summary(df: pd.DataFrame, dimensions: list[str]) -> pd.DataFrame:
    """Aggregate churn and revenue measures by one or more dimensions."""
    grouped = (
        df.groupby(dimensions, observed=True)
        .agg(
            customers=("customer_id", "nunique"),
            churned_customers=("is_churned", "sum"),
            mrr=("mrr", "sum"),
            arpu=("arpu", "mean"),
            avg_tenure=("tenure_months", "mean"),
            avg_satisfaction=("satisfaction_score", "mean"),
            avg_support_tickets=("support_tickets", "mean"),
            avg_network_incidents=("network_incidents", "mean"),
        )
        .reset_index()
    )
    grouped["churn_rate"] = grouped["churned_customers"] / grouped["customers"]
    return grouped.sort_values(["churn_rate", "mrr"], ascending=[False, False]).round(4)


def write_outputs(df: pd.DataFrame) -> None:
    """Write reusable extracts for reporting and Power BI validation."""
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    df.to_csv(PROCESSED_DIR / "telecom_customers_enriched.csv", index=False)
    summarize_overall(df).to_csv(REPORTS_DIR / "executive_kpis.csv", index=False)
    segment_summary(df, ["contract"]).to_csv(REPORTS_DIR / "churn_by_contract.csv", index=False)
    segment_summary(df, ["region"]).to_csv(REPORTS_DIR / "churn_by_region.csv", index=False)
    segment_summary(df, ["internet_service", "contract"]).to_csv(
        REPORTS_DIR / "product_contract_performance.csv", index=False
    )
    segment_summary(df, ["risk_band"]).to_csv(REPORTS_DIR / "risk_band_summary.csv", index=False)
    segment_summary(df, ["network_quality_band", "satisfaction_band"]).to_csv(
        REPORTS_DIR / "service_quality_churn.csv", index=False
    )


def main() -> None:
    """Run the complete Pandas analysis workflow."""
    raw = load_data()
    enriched = add_features(raw)
    write_outputs(enriched)
    print("Telecom analysis complete")
    print(summarize_overall(enriched).to_string(index=False))


if __name__ == "__main__":
    main()
