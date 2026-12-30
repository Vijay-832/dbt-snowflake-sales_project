WITH base AS (
    SELECT
        REPLACE(TRIM(CUSTOMER_ID), 'NA-', 'USA-')      AS CUSTOMER_ID,
        TRIM(CUSTOMER_NAME)                            AS CUSTOMER_NAME,
        AGE::INT                                       AS AGE,
        LOWER(TRIM(EMAIL))                             AS EMAIL,
        TRIM(PHONE_NUMBER)                             AS PHONE_NUMBER,
        TRIM(CITY)                                     AS CITY,
        TRIM(STATE)                                    AS STATE,
        UPPER(TRIM(COUNTRY))                           AS COUNTRY,
        TRIM(PINCODE)                                  AS PINCODE,
        INITCAP(TRIM(CUSTOMER_SEGMENT))                AS CUSTOMER_SEGMENT,
        REGISTRATION_DATE::DATE                        AS REGISTRATION_DATE,
        UPPER(TRIM(PREFERRED_CURRENCY))                AS PREFERRED_CURRENCY,
        REPLACE(UPPER(TRIM(SOURCE_REGION)), 'NA', 'USA') AS SOURCE_REGION,
        ROW_NUMBER() OVER (
            PARTITION BY REPLACE(TRIM(CUSTOMER_ID), 'NA-', 'USA-')
            ORDER BY REGISTRATION_DATE DESC
        )                                              AS RN
    FROM {{ source('SILVER', 'silver_customer') }}
    WHERE CUSTOMER_ID IS NOT NULL
)

SELECT
    MD5(CUSTOMER_ID) AS CUSTOMER_KEY,
    CUSTOMER_ID,
    CUSTOMER_NAME,
    AGE,
    CASE
        WHEN AGE < 25 THEN 'Under 25'
        WHEN AGE BETWEEN 25 AND 34 THEN '25-34'
        WHEN AGE BETWEEN 35 AND 44 THEN '35-44'
        WHEN AGE BETWEEN 45 AND 54 THEN '45-54'
        WHEN AGE >= 55 THEN '55+'
        ELSE 'Unknown'
    END              AS AGE_GROUP,
    EMAIL,
    PHONE_NUMBER,
    CITY,
    STATE,
    COUNTRY,
    PINCODE,
    CUSTOMER_SEGMENT,
    REGISTRATION_DATE,
    PREFERRED_CURRENCY,
    SOURCE_REGION
FROM base
WHERE RN = 1