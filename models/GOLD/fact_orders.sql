WITH unioned_orders AS (
    SELECT
        TRIM(ORDER_ID)                              AS ORDER_ID,
        TRIM(ORDER_NUMBER)                          AS ORDER_NUMBER,
        TRIM(CUSTOMER_ID)                           AS CUSTOMER_ID,
        ORDER_DATE::DATE                            AS ORDER_DATE,
        AMOUNT::NUMBER(12, 2)                       AS AMOUNT_LOCAL,
        UPPER(TRIM(TRANSACTION_CURRENCY))           AS TRANSACTION_CURRENCY,
        INITCAP(TRIM(PAYMENT_METHOD))               AS PAYMENT_METHOD,
        INITCAP(TRIM(ORDER_STATUS))                 AS ORDER_STATUS,
        INITCAP(TRIM(SALES_CHANNEL))                AS SALES_CHANNEL,
        INITCAP(TRIM(PRODUCT_CATEGORY))             AS PRODUCT_CATEGORY,
        UPPER(TRIM(SOURCE_REGION))                  AS SOURCE_REGION
    FROM {{ source('silver', 'SILVER_ORDER_IND') }}
    WHERE ORDER_ID IS NOT NULL

    UNION ALL

    SELECT
        REPLACE(TRIM(ORDER_ID),     'NA-', 'USA-')      AS ORDER_ID,
        REPLACE(TRIM(ORDER_NUMBER), 'NA-', 'USA-')      AS ORDER_NUMBER,
        REPLACE(TRIM(CUSTOMER_ID),  'NA-', 'USA-')      AS CUSTOMER_ID,
        ORDER_DATE::DATE                                AS ORDER_DATE,
        AMOUNT::NUMBER(12, 2)                           AS AMOUNT_LOCAL,
        UPPER(TRIM(TRANSACTION_CURRENCY))               AS TRANSACTION_CURRENCY,
        INITCAP(TRIM(PAYMENT_METHOD))                   AS PAYMENT_METHOD,
        INITCAP(TRIM(ORDER_STATUS))                     AS ORDER_STATUS,
        INITCAP(TRIM(SALES_CHANNEL))                    AS SALES_CHANNEL,
        INITCAP(TRIM(PRODUCT_CATEGORY))                 AS PRODUCT_CATEGORY,
        REPLACE(UPPER(TRIM(SOURCE_REGION)), 'NA', 'USA') AS SOURCE_REGION
    FROM {{ source('silver', 'SILVER_ORDER_NA') }}
    WHERE ORDER_ID IS NOT NULL
),

deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY ORDER_ID
            ORDER BY ORDER_DATE DESC
        ) AS RN
    FROM unioned_orders
)

SELECT
    MD5(ORDER_ID)                                  AS ORDER_KEY,
    ORDER_ID,
    ORDER_NUMBER,
    MD5(CUSTOMER_ID)                               AS CUSTOMER_KEY,
    CUSTOMER_ID,
    TO_NUMBER(TO_CHAR(ORDER_DATE, 'YYYYMMDD'))     AS DATE_KEY,
    ORDER_DATE,
    MD5(UPPER(PRODUCT_CATEGORY))                   AS PRODUCT_CATEGORY_KEY,
    ORDER_STATUS,
    PAYMENT_METHOD,
    SALES_CHANNEL,
    SOURCE_REGION,
    TRANSACTION_CURRENCY,
    AMOUNT_LOCAL,
    CASE
        WHEN TRANSACTION_CURRENCY = 'USD' THEN AMOUNT_LOCAL
        WHEN TRANSACTION_CURRENCY = 'INR' THEN ROUND(AMOUNT_LOCAL / 84.50, 2)
        ELSE AMOUNT_LOCAL
    END                                            AS AMOUNT_USD
FROM deduped
WHERE RN = 1