# 💳 Fintech Payment Analytics Dashboard
> **An End-to-End Data Analytics Project: Microsoft Excel ➡️ SQL (BigQuery) ➡️ Python ➡️ Power BI**

---

## 📌 Project Overview

> 📦 **Dataset:** 250,000 UPI transaction records | 10 Indian States | Jan 2024 – Dec 2024 | Source: Simulated UPI Transaction Dataset

This project delivers an end-to-end data pipeline and analysis workflow, transforming a raw UPI fintech transaction dataset into an enterprise-grade interactive dashboard. The project spans across the complete data analysis lifecycle: **Data Inspection** (Excel), **Data Cleaning & Transformation** (SQL), **Exploratory Data Analysis** (Python), and **Data Modeling & Visualization** (Power BI).

The primary focus is to convert 250,000 raw transaction records into a **reliable, single source of truth** — enabling executive-level monitoring of transaction performance, peak activity patterns, merchant category trends, and geographical distribution across 10 Indian states.

---

## 🎯 Objectives

- **Monitor Transaction KPIs:** Track Total Transactions, Success Rate, Failed Transactions, and Total Amount.
- **Identify Peak Activity Patterns:** Analyze hourly and monthly transaction trends to identify peak periods.
- **Merchant & Geographic Analysis:** Breakdown transaction distributions by merchant category and state.
- **Device & Network Insights:** Understand which devices and networks dominate UPI transaction activity.
- **Interactive Decision-Making:** Deliver dynamic slicing capabilities by Calendar, Transaction Type, and Status.

---

## 🛠️ Tools & Technologies

| Phase | Tools | Key Functions |
| :--- | :--- | :--- |
| **Inspection** | Microsoft Excel | Initial data profiling, anomaly detection, and schema assessment. |
| **Data Cleaning** | Google BigQuery (SQL) | Data type casting, string standardization, and null validation. |
| **EDA** | Python (Pandas, Matplotlib, Seaborn) | Statistical distribution profiling and transaction pattern analysis. |
| **Data Modeling** | Power BI (DAX) | Calendar Table development, dynamic KPI measures, and interactive dashboard. |

---

## 🔄 Project Workflow

1. **Data Inspection (Excel):** Evaluated raw data structures, identified column formats, and mapped out data transformation requirements.
2. **Data Cleaning (SQL):** Executed standardization queries to cast data types, apply string formatting, and enforce strict null validation across all columns.
3. **Exploratory Data Analysis (Python):** Investigated transaction distributions, peak hour patterns, merchant trends, and correlation between key variables.
4. **Data Modeling & Visualization (Power BI):** Built a Calendar Table with time intelligence features, formulated core DAX measures, and developed an interactive dark-theme dashboard.

---

## 🧹 Data Cleaning & SQL Implementation

The raw dataset was a simulated UPI transaction dataset. While no critical anomalies were detected during initial Excel inspection, the SQL transformation pipeline focused on enforcing strict data type casting, string standardization, and null validation across all 17 columns:

- **String Standardization** — Applied `UPPER(TRIM())` for identifiers and status fields, `INITCAP(TRIM())` for categorical text fields.
- **Timestamp Casting** — Renamed and cast `timestamp` → `transaction_timestamp` as `TIMESTAMP` to avoid reserved keyword conflicts in BigQuery.
- **Boolean Casting** — Converted `fraud_flag` and `is_weekend` to `BOOL` for proper binary handling.
- **Financial Validation** — Enforced `amount_inr > 0` to exclude zero-value or invalid transactions.
- **Null Validation** — Applied `NULLIF(TRIM(...), '') IS NOT NULL` across all string columns to eliminate ghost/empty rows.
- **Comprehensive Validation** — Post-cleaning checks included duplicate detection, distinct value verification, numeric anomaly checks, and fraud distribution analysis.

<details>
<summary>📂 Click to expand SQL Query</summary>

### Data Cleaning & Standardization Query (BigQuery)
```sql
CREATE OR REPLACE TABLE
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`
AS

SELECT
    -- Transaction Information
    UPPER(TRIM(CAST(transaction_id AS STRING))) AS transaction_id,
    CAST(timestamp AS TIMESTAMP) AS transaction_timestamp,
    TRIM(CAST(transaction_type AS STRING)) AS transaction_type,
    INITCAP(TRIM(CAST(merchant_category AS STRING))) AS merchant_category,

    -- Financial Information
    CAST(amount_inr AS NUMERIC) AS amount_inr,
    UPPER(TRIM(CAST(transaction_status AS STRING))) AS transaction_status,

    -- Customer Demographics
    TRIM(CAST(sender_age_group AS STRING)) AS sender_age_group,
    TRIM(CAST(receiver_age_group AS STRING)) AS receiver_age_group,
    INITCAP(TRIM(CAST(sender_state AS STRING))) AS sender_state,

    -- Banking Information
    TRIM(CAST(sender_bank AS STRING)) AS sender_bank,
    TRIM(CAST(receiver_bank AS STRING)) AS receiver_bank,

    -- Device & Network
    TRIM(CAST(device_type AS STRING)) AS device_type,
    UPPER(TRIM(CAST(network_type AS STRING))) AS network_type,

    -- Fraud & Time Features
    CAST(fraud_flag AS BOOL) AS fraud_flag,
    CAST(hour_of_day AS INT64) AS hour_of_day,
    INITCAP(TRIM(CAST(day_of_week AS STRING))) AS day_of_week,
    CAST(is_weekend AS BOOL) AS is_weekend

FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_raw`

WHERE
    -- Transaction Information
    NULLIF(TRIM(CAST(transaction_id AS STRING)), '') IS NOT NULL
    AND timestamp IS NOT NULL
    AND NULLIF(TRIM(CAST(transaction_type AS STRING)), '') IS NOT NULL
    AND NULLIF(TRIM(CAST(merchant_category AS STRING)), '') IS NOT NULL

    -- Financial Information
    AND amount_inr IS NOT NULL
    AND amount_inr > 0
    AND NULLIF(TRIM(CAST(transaction_status AS STRING)), '') IS NOT NULL

    -- Customer Demographics
    AND NULLIF(TRIM(CAST(sender_age_group AS STRING)), '') IS NOT NULL
    AND NULLIF(TRIM(CAST(receiver_age_group AS STRING)), '') IS NOT NULL
    AND NULLIF(TRIM(CAST(sender_state AS STRING)), '') IS NOT NULL

    -- Banking Information
    AND NULLIF(TRIM(CAST(sender_bank AS STRING)), '') IS NOT NULL
    AND NULLIF(TRIM(CAST(receiver_bank AS STRING)), '') IS NOT NULL

    -- Device & Network
    AND NULLIF(TRIM(CAST(device_type AS STRING)), '') IS NOT NULL
    AND NULLIF(TRIM(CAST(network_type AS STRING)), '') IS NOT NULL

    -- Fraud & Time Features
    AND fraud_flag IS NOT NULL
    AND hour_of_day IS NOT NULL
    AND NULLIF(TRIM(CAST(day_of_week AS STRING)), '') IS NOT NULL
    AND is_weekend IS NOT NULL
```
</details>

---

## 📊 DAX & Data Modeling Features

To enable time intelligence and dynamic KPI tracking, a **Calendar Table** was built using DAX and connected to the transaction fact table via a `One-to-Many (1:*)` relationship.

<details>
<summary>📂 Click to expand DAX Query</summary>

### Calendar Table
```dax
Calendar = 
ADDCOLUMNS(
    CALENDAR(
        MIN(fintech_transaction_dataset_final[transaction_timestamp]),
        MAX(fintech_transaction_dataset_final[transaction_timestamp])
    ),
    "Year", YEAR([Date]),
    "Month Number", MONTH([Date]),
    "Month Name", FORMAT([Date], "MMM"),
    "Quarter", "Q" & QUARTER([Date]),
    "Day Name", FORMAT([Date], "dddd"),
    "Is Weekend", IF(WEEKDAY([Date], 2) >= 6, "Weekend", "Weekday")
)
```

### Core KPI Measures
```dax
CARD Total Transactions = COUNTROWS(fintech_transaction_dataset_final)

CARD Total Amount (INR) = SUM(fintech_transaction_dataset_final[amount_inr])

CARD Success Rate = 
DIVIDE(
    CALCULATE(
        COUNTROWS(fintech_transaction_dataset_final),
        fintech_transaction_dataset_final[transaction_status] = "SUCCESS"
    ),
    [CARD Total Transactions]
)

CARD Failed Transactions = 
CALCULATE(
    COUNTROWS(fintech_transaction_dataset_final),
    fintech_transaction_dataset_final[transaction_status] = "FAILED"
)
```
</details>

---

## 🐍 Python EDA — Key Visualizations

To uncover transaction patterns, peak activity hours, and variable correlations, exploratory data analysis was conducted using `Pandas`, `Matplotlib`, and `Seaborn`. Below are the four most impactful analyses:

<details>
<summary>📂 Click to expand Python EDA Snippets</summary>

### 1. ⏰ Transaction Trend by Hour
Identifies peak transaction hours throughout the day — revealing when UPI activity is highest and lowest.

```python
transaction_hour = df.groupby('hour_of_day')['transaction_id'].count()

plt.figure(figsize=(10,5))

transaction_hour.plot(kind='line')

plt.title('Transaction Trend by Hour')
plt.xlabel('Hour of Day')
plt.ylabel('Total Transactions')

plt.show()
```

---

### 2. ✅ Success vs Failed Transactions
Visual proof of overall transaction reliability — directly backing the **95.05% Success Rate** KPI.

```python
plt.figure(figsize=(6,5))

sns.countplot(
    x='transaction_status',
    data=df
)

plt.title('Success vs Failed Transactions')
plt.xlabel('Transaction Status')
plt.ylabel('Total Transactions')

plt.show()
```

---

### 3. 🏪 Transaction by Merchant Category
Identifies the most popular merchant categories by transaction volume — confirming Grocery and Food as the dominant spending categories.

```python
top_merchant = df.groupby('merchant_category')['transaction_id'] \
                 .count() \
                 .sort_values(ascending=False)

top_merchant.plot(
    kind='bar',
    figsize=(10,5)
)

plt.title('Transaction by Merchant Category')
plt.xlabel('Merchant Category')
plt.ylabel('Total Transactions')
plt.xticks(rotation=45)

plt.show()
```

---

### 4. 🔥 Correlation Heatmap
Analyzes relationships between transaction amount, hour of day, and fraud indicators — revealing how these variables interact.

```python
correlation = df[[
    'amount_inr',
    'hour_of_day',
    'fraud_flag'
]].corr()

plt.figure(figsize=(6,5))

sns.heatmap(
    correlation,
    annot=True,
    cmap='coolwarm'
)

plt.title('Correlation Heatmap')

plt.show()
```

</details>

---

## ⚙️ Dashboard Features

- KPI Cards (Total Transactions, Success Rate, Failed Transactions, Total Amount)
- Transaction Trend by Month Analysis
- Peak Transaction Hour Visualization
- Top Merchant Category Breakdown
- Transaction by Device & Network (Donut Chart)
- Transaction by State Geographic Analysis
- Interactive Slicers (Calendar, Transaction Type, Status)

---

## 🖥️ Dashboard Preview

![Dashboard Preview](images/fintech_transaction_analysis_dashboard.png)

---

## 💡 Key Business Insights

- ✅ **High Transaction Reliability:** The platform maintains a strong **95.05% Success Rate** across **250K total transactions** — reflecting a robust and stable UPI infrastructure.
- ⏰ **Peak Hour Surge:** Transaction activity peaks sharply between **19:00 - 21:00 (7 - 9 PM)**, indicating evening hours as the dominant window for UPI activity. Infrastructure scaling and operational monitoring should heavily prioritize this window to maintain platform stability.
- 🏪 **Merchant Dominance:** **Grocery and Food** categories collectively dominate transaction volume — signaling strong everyday consumer spending patterns on the platform.
- 🌍 **Geographic Concentration:** **Maharashtra** leads all states in total transaction amount, followed closely by **Uttar Pradesh** and **Karnataka** — making these three states the core revenue markets.
- 📱 **Android Dominance:** **75.11% of transactions** are conducted via Android devices — highlighting Android as the primary platform that should be prioritized for UX optimization and feature rollout.

---

## 🎯 Strategic Recommendations

- **Scale Infrastructure at Peak Hours** — Automatically deploy additional cloud computing/server resources during the 7 - 9 PM peak window to effectively prevent system latency or transaction processing failures under heavy loads.
- **Double Down on Grocery & Food Merchants** — Develop targeted cashback or loyalty programs for top merchant categories to increase transaction frequency and platform stickiness.
- **Hyper-Localize to Top 3 States** — Marketing and partnership efforts should prioritize Maharashtra, Uttar Pradesh, and Karnataka while investigating lower-performing states for growth opportunities.

---

## 📚 What I Learned

- Renaming reserved keywords like `timestamp` in BigQuery is critical — column naming conflicts can cause silent errors that are hard to debug downstream
- A Calendar Table with `ADDCOLUMNS` unlocks proper time intelligence in Power BI — without it, monthly trend sorting breaks alphabetically instead of chronologically
- `fraud_flag` as BOOL must be converted to INT before `.corr()` in Pandas — boolean types are excluded from correlation calculations

---

## 👤 Author
Robby Adriansyah Fadillah
