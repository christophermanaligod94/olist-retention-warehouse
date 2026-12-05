
WITH first_orders AS (
    SELECT
        customer_key,
        order_id,
        purchased_at,
        delivered_at,
        items_total,
        freight_total,
        payment_total,
        delay_days,
        is_late,
        review_score,

        ROW_NUMBER() OVER (
            PARTITION BY customer_key
            ORDER BY purchased_at, order_id
        ) AS rn

    FROM fact_orders
    WHERE order_status = 'delivered'
      AND delivered_at IS NOT NULL
      AND review_score IS NOT NULL
),

cutoff AS (
    SELECT MAX(purchased_at) AS max_dt
    FROM fact_orders
),

repeat_orders AS (
    SELECT
        f.customer_key,
        f.order_id,
        MIN(n.purchased_at) AS next_purchase

    FROM first_orders f

    LEFT JOIN fact_orders n
        ON f.customer_key = n.customer_key
       AND n.purchased_at > f.purchased_at
       AND n.order_status NOT IN ('canceled', 'unavailable')

    WHERE f.rn = 1

    GROUP BY
        f.customer_key,
        f.order_id
)

SELECT
    f.customer_key,
    f.order_id,
    f.purchased_at,
    f.delivered_at,
    f.items_total,
    f.freight_total,
    f.payment_total,
    f.delay_days,
    f.is_late,
    f.review_score,

    CASE
        WHEN r.next_purchase <= DATE_ADD(
            f.purchased_at,
            INTERVAL 180 DAY
        )
        THEN 1
        ELSE 0
    END AS repeat_180d

FROM first_orders f

JOIN repeat_orders r
    ON f.customer_key = r.customer_key
   AND f.order_id = r.order_id

CROSS JOIN cutoff c

WHERE f.rn = 1
  AND f.purchased_at <= DATE_SUB(
      c.max_dt,
      INTERVAL 180 DAY
  )
  AND f.delivered_at IS NOT NULL
  AND f.review_score IS NOT NULL;
