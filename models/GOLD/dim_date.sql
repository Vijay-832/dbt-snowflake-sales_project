WITH dates AS (
    SELECT DISTINCT ORDER_DATE::DATE AS FULL_DATE
    FROM {{ source('silver', 'SILVER_ORDER_IND') }}
    WHERE ORDER_DATE IS NOT NULL

    UNION

    SELECT DISTINCT ORDER_DATE::DATE AS FULL_DATE
    FROM {{ source('silver', 'SILVER_ORDER_NA') }}
    WHERE ORDER_DATE IS NOT NULL
)

SELECT
    TO_NUMBER(TO_CHAR(FULL_DATE, 'YYYYMMDD'))      AS DATE_KEY,
    FULL_DATE,
    YEAR(FULL_DATE)                                AS YEAR,
    QUARTER(FULL_DATE)                             AS QUARTER,
    MONTH(FULL_DATE)                               AS MONTH_NUM,
    TO_CHAR(FULL_DATE, 'MON')                      AS MONTH_NAME,
    DAYNAME(FULL_DATE)                             AS DAY_NAME,
    CASE WHEN DAYOFWEEKISO(FULL_DATE) IN (6, 7)
         THEN TRUE ELSE FALSE END                  AS IS_WEEKEND
FROM dates