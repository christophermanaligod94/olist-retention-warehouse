USE olist_dw;


INSERT INTO fact_orders (
    order_id,
    customer_key,
    purchase_date_key,
    order_status,
    purchased_at,
    delivered_at,
    estimated_delivery_at,
    delay_days,
    is_late,
    items_total,
    freight_total,
    payment_total,
    review_score
)

WITH
-- Aggregate item prices and freight per order
item_totals AS (
    SELECT
        order_id,
        SUM(price) AS items_total,
        SUM(freight_value) AS freight_total
    FROM stg_order_items
    GROUP BY order_id
),

-- Aggregate payments per order
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM stg_order_payments
    GROUP BY order_id
),

-- Average reviews per order
review_totals AS (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM stg_order_reviews
    GROUP BY order_id
)

SELECT
    o.order_id,
    dc.customer_key,

    CAST(
        DATE_FORMAT(
            STR_TO_DATE(o.order_purchase_timestamp, '%Y-%m-%d %H:%i:%s'),
            '%Y%m%d'
        ) AS UNSIGNED
    ) AS purchase_date_key,

    o.order_status,

    STR_TO_DATE(
        o.order_purchase_timestamp,
        '%Y-%m-%d %H:%i:%s'
    ) AS purchased_at,

    STR_TO_DATE(
        o.order_delivered_customer_date,
        '%Y-%m-%d %H:%i:%s'
    ) AS delivered_at,

    STR_TO_DATE(
        o.order_estimated_delivery_date,
        '%Y-%m-%d %H:%i:%s'
    ) AS estimated_delivery_at,

    CASE
        WHEN o.order_status = 'delivered'
             AND o.order_delivered_customer_date IS NOT NULL
             AND o.order_estimated_delivery_date IS NOT NULL
        THEN DATEDIFF(
            STR_TO_DATE(o.order_delivered_customer_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(o.order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
        )
        ELSE NULL
    END AS delay_days,

    CASE
        WHEN o.order_status = 'delivered'
             AND o.order_delivered_customer_date IS NOT NULL
             AND o.order_estimated_delivery_date IS NOT NULL
        THEN
            CASE
                WHEN DATEDIFF(
                    STR_TO_DATE(o.order_delivered_customer_date, '%Y-%m-%d %H:%i:%s'),
                    STR_TO_DATE(o.order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
                ) > 0
                THEN 1
                ELSE 0
            END
        ELSE NULL
    END AS is_late,

    COALESCE(i.items_total, 0) AS items_total,
    COALESCE(i.freight_total, 0) AS freight_total,
    COALESCE(p.payment_total, 0) AS payment_total,
    r.review_score

FROM stg_orders o

JOIN stg_customers sc
    ON o.customer_id = sc.customer_id

JOIN dim_customer dc
    ON sc.customer_unique_id = dc.customer_unique_id

LEFT JOIN item_totals i
    ON o.order_id = i.order_id

LEFT JOIN payment_totals p
    ON o.order_id = p.order_id

LEFT JOIN review_totals r
    ON o.order_id = r.order_id;

-- =========================================
-- 2. LOAD FACT_ORDER_ITEMS
-- Grain: one row per order item
-- =========================================

INSERT INTO fact_order_items (
    order_id,
    order_item_id,
    product_key,
    seller_key,
    price,
    freight_value
)

SELECT
    oi.order_id,
    oi.order_item_id,
    dp.product_key,
    ds.seller_key,
    oi.price,
    oi.freight_value

FROM stg_order_items oi

JOIN dim_product dp
    ON oi.product_id = dp.product_id

JOIN dim_seller ds
    ON oi.seller_id = ds.seller_id;