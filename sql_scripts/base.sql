WITH base AS (
    SELECT
        SUBSTR(created_at_utc, 1, 10) AS created_date_iso,
        LOWER(TRIM(order_status)) AS order_status_clean,
        ROW_NUMBER() OVER ( PARTITION BY order_id ORDER BY created_at_utc) AS rn,
        *
    FROM fact_orders
),

filtered AS (
    SELECT *
    FROM base
    WHERE
      1=1
      AND quantity > 0
      AND country_code IS NOT NULL
      AND country_code <> 'XX'
      AND rn = 1
      -- AND order_date <= created_date_iso
      AND order_date = created_date_iso
),

customers AS (
    SELECT *
    FROM dim_customers
),

products AS (
    SELECT *
    FROM dim_products
),

master_data AS (
    SELECT *
--        ord.*,
--        cust.*,
--        prod.*
    FROM filtered ord
    LEFT JOIN customers cust
        ON cust.customer_id = ord.customer_id
    LEFT JOIN products prod
        ON prod.product_id = ord.product_id
)

SELECT *
FROM master_data;