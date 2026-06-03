

-- Menampilkan dataset raw
SELECT * 
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_raw`

-- Menampilkan total jumlah kolom
SELECT 
    COUNT(*) AS total_columns
FROM
`fintech-transaction-analysis.transaction_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'transaction_dataset_raw'

-- Menampilkan total jumlah baris
SELECT 
    COUNT(*) AS total_rows
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_raw`

-- Menampilkan tipe data setiap kolom
SELECT 
    column_name,
    data_type
FROM
`fintech-transaction-analysis.transaction_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'transaction_dataset_raw'

-- Standarisasi, validasi, dan mengubah tipe data setiap kolom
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

-- Menampilkan total baris dataset setelah di cleaning
SELECT 
    COUNT(*) AS total_rows
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`

-- Menampilkan tipe data setiap kolom setelah di cleaning
SELECT 
    column_name,
    data_type
FROM
`fintech-transaction-analysis.transaction_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'transaction_dataset_cleaned'

-- Cek duplicate transaction_id
SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`
GROUP BY transaction_id
HAVING COUNT(*) > 1

-- Cek duplicate full rows
SELECT
    *,
    COUNT(*) AS duplicate_count
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`
GROUP BY ALL
HAVING COUNT(*) > 1

-- Cek Distinct Values
-- Mendapatkan list nama nilai unik seluruh kolom kategori sekaligus
SELECT
    STRING_AGG(DISTINCT transaction_status, ', ') AS list_status,
    STRING_AGG(DISTINCT transaction_type, ', ') AS list_type,
    STRING_AGG(DISTINCT merchant_category, ', ') AS list_merchant,
    STRING_AGG(DISTINCT network_type, ', ') AS list_network,
    STRING_AGG(DISTINCT device_type, ', ') AS list_device
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`

-- Cek anomaly numeric
-- amount_inr
SELECT
    MIN(amount_inr) AS min_amount,
    MAX(amount_inr) AS max_amount,
    AVG(amount_inr) AS avg_amount
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`

-- hour_of_day
SELECT
    MIN(hour_of_day) AS min_hour,
    MAX(hour_of_day) AS max_hour
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`


-- Cek Fraud Distribution
SELECT
    fraud_flag,
    COUNT(*) AS total_transactions
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`
GROUP BY fraud_flag

-- Membuat Final Table
CREATE OR REPLACE TABLE
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_final`
AS

SELECT *
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_cleaned`

-- Menampilkan Final Table
SELECT * 
FROM
`fintech-transaction-analysis.transaction_analysis.transaction_dataset_final`
