WITH customers_ind AS (
    SELECT
        TRIM(CUSTOMER_ID)                                  AS CUSTOMER_ID,
        TRIM(CUSTOMER_NAME)                                AS CUSTOMER_NAME,
        TRY_TO_NUMBER(TRIM(AGE))::INT                      AS AGE,
        TRIM(PHONE_NUMBER)                                 AS PHONE_NUMBER,
        LOWER(TRIM(EMAIL))                                 AS EMAIL,
        TRIM(ADDRESS)                                      AS ADDRESS,
        TRIM(CITY)                                         AS CITY,
        INITCAP(TRIM(STATE))                               AS STATE,
        UPPER(TRIM(COUNTRY))                               AS COUNTRY,
        TRIM(PINCODE)                                      AS PINCODE,
        TRIM(LICENSE_NUMBER)                               AS LICENSE_NUMBER,
        TRIM(IDENTITY_NUMBER)                              AS IDENTITY_NUMBER,
        INITCAP(TRIM(CUSTOMER_SEGMENT))                    AS CUSTOMER_SEGMENT,
        TRY_TO_DATE(TRIM(REGISTRATION_DATE), 'YYYY-MM-DD') AS REGISTRATION_DATE,
        UPPER(TRIM(PREFERRED_CURRENCY))                    AS PREFERRED_CURRENCY,
        UPPER(TRIM(SOURCE_REGION))                         AS SOURCE_REGION,
        SOURCE_FILE,
        LOADED_AT
    FROM {{ source('bronze', 'CUSTOMERS_IND_RAW') }}
    WHERE CUSTOMER_ID IS NOT NULL
),

customers_na AS (
    SELECT
        REPLACE(TRIM(CUSTOMER_ID),     'NA-', 'USA-')      AS CUSTOMER_ID,
        TRIM(CUSTOMER_NAME)                                AS CUSTOMER_NAME,
        TRY_TO_NUMBER(TRIM(AGE))::INT                      AS AGE,
        TRIM(PHONE_NUMBER)                                 AS PHONE_NUMBER,
        LOWER(TRIM(EMAIL))                                 AS EMAIL,
        TRIM(ADDRESS)                                      AS ADDRESS,
        TRIM(CITY)                                         AS CITY,
        UPPER(TRIM(STATE))                                 AS STATE,
        UPPER(TRIM(COUNTRY))                               AS COUNTRY,
        TRIM(PINCODE)                                      AS PINCODE,
        REPLACE(TRIM(LICENSE_NUMBER),  'NA-', 'USA-')      AS LICENSE_NUMBER,
        REPLACE(TRIM(IDENTITY_NUMBER), 'NA-', 'USA-')      AS IDENTITY_NUMBER,
        INITCAP(TRIM(CUSTOMER_SEGMENT))                    AS CUSTOMER_SEGMENT,
        TRY_TO_DATE(TRIM(REGISTRATION_DATE), 'YYYY-MM-DD') AS REGISTRATION_DATE,
        UPPER(TRIM(PREFERRED_CURRENCY))                    AS PREFERRED_CURRENCY,
        REPLACE(UPPER(TRIM(SOURCE_REGION)), 'NA', 'USA')   AS SOURCE_REGION,
        SOURCE_FILE,
        LOADED_AT
    FROM {{ source('bronze', 'CUSTOMERS_NA_RAW') }}
    WHERE CUSTOMER_ID IS NOT NULL
),

unioned AS (
    SELECT * FROM customers_ind
    UNION ALL
    SELECT * FROM customers_na
)

SELECT
    *,
    CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS SILVER_UPDATED_AT
FROM unioned
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CUSTOMER_ID
    ORDER BY LOADED_AT DESC
) = 1