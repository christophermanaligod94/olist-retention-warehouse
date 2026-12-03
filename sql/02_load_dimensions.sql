USE olist_dw;

INSERT INTO dim_customer (
    customer_unique_id,
    city,
    state
)
WITH ranked_customers AS (
    SELECT
        c.customer_unique_id,
        c.customer_city,
        c.customer_state,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY
                o.order_purchase_timestamp DESC,
                c.customer_id DESC
        ) AS row_num

    FROM stg_customers c
    JOIN stg_orders o
        ON c.customer_id = o.customer_id
)

SELECT
    customer_unique_id,
    customer_city,
    customer_state
FROM ranked_customers
WHERE row_num = 1;

INSERT INTO dim_product (
    product_id,
    category_name,
    category_name_english,
    product_weight_g
)
SELECT
    p.product_id,
    p.product_category_name,
    t.product_category_name_english,
    p.product_weight_g
FROM stg_products p
LEFT JOIN stg_product_category_name_translation t
    ON p.product_category_name = t.product_category_name;

INSERT INTO dim_seller (
    seller_id,
    city,
    state
)
SELECT
    seller_id,
    seller_city,
    seller_state
FROM stg_sellers;

INSERT INTO dim_date (
    date_key,
    full_date,
    year,
    month,
    quarter,
    day,
    weekday
)
WITH RECURSIVE calendar AS (
    SELECT DATE('2016-09-04') AS full_date

    UNION ALL

    SELECT DATE_ADD(full_date, INTERVAL 1 DAY)
    FROM calendar
    WHERE full_date < '2018-10-17'
)
SELECT
    CAST(DATE_FORMAT(full_date, '%Y%m%d') AS UNSIGNED),
    full_date,
    YEAR(full_date),
    MONTH(full_date),
    QUARTER(full_date),
    DAY(full_date),
    DAYNAME(full_date)
FROM calendar;