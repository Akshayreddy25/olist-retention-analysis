-- 1. Overall repeat-customer rate
-- A repeat customer is someone with more than one delivered order.

WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct,
    ROUND(AVG(order_count), 2) AS avg_orders_per_customer,
    MAX(order_count) AS max_orders_by_customer
FROM customer_order_counts;


-- 2. Time between purchases and retention-window comparison
-- Measures the percentage of repeat-purchase events occurring within
-- 30, 60, 90, and 180 days.

WITH ordered_purchases AS (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS previous_order_timestamp
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
purchase_gaps AS (
    SELECT
        customer_unique_id,
        EXTRACT(
            DAY FROM order_purchase_timestamp - previous_order_timestamp
        )::INTEGER AS gap_days
    FROM ordered_purchases
    WHERE previous_order_timestamp IS NOT NULL
)
SELECT
    COUNT(*) AS repeat_purchase_events,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE gap_days <= 30)
        / NULLIF(COUNT(*), 0),
        2
    ) AS within_30_days_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE gap_days <= 60)
        / NULLIF(COUNT(*), 0),
        2
    ) AS within_60_days_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE gap_days <= 90)
        / NULLIF(COUNT(*), 0),
        2
    ) AS within_90_days_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE gap_days <= 180)
        / NULLIF(COUNT(*), 0),
        2
    ) AS within_180_days_pct
FROM purchase_gaps;