
USE olist_dw;

-- TEST 1: Duplicate order IDs
-- Expected: zero rows
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM fact_orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- TEST 2: Orders without a matching customer
-- Expected: zero rows
SELECT
    fo.order_id,
    fo.customer_key
FROM fact_orders fo
LEFT JOIN dim_customer dc
    ON fo.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL;


-- TEST 3: Negative item prices or freight values
-- Expected: zero rows
SELECT
    order_id,
    order_item_id,
    price,
    freight_value
FROM fact_order_items
WHERE price < 0
   OR freight_value < 0;


-- TEST 4: Delivery date before purchase date
-- Expected: zero rows
SELECT
    order_id,
    purchased_at,
    delivered_at
FROM fact_orders
WHERE delivered_at < purchased_at;


-- TEST 5: Fact orders count must match staging orders count
-- Expected: zero rows
SELECT
    (SELECT COUNT(*) FROM fact_orders) AS fact_count,
    (SELECT COUNT(*) FROM stg_orders) AS staging_count
WHERE
    (SELECT COUNT(*) FROM fact_orders)
    <>
    (SELECT COUNT(*) FROM stg_orders);
