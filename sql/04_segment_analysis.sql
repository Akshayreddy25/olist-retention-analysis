-- 1. Repeat-customer rate by state
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        c.customer_unique_id,
        c.customer_state
)
SELECT
    customer_state,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct
FROM customer_order_counts
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY repeat_customer_rate_pct DESC;


-- 2. Repeat-customer rate by product category
WITH customer_category_orders AS (
    SELECT
        c.customer_unique_id,
        p.product_category_name,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
    GROUP BY
        c.customer_unique_id,
        p.product_category_name
)
SELECT
    product_category_name,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct
FROM customer_category_orders
GROUP BY product_category_name
HAVING COUNT(*) >= 500
ORDER BY repeat_customer_rate_pct DESC;


-- 3. First-delivery status and repeat-customer rate
WITH ranked_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS order_number,
        COUNT(*) OVER (
            PARTITION BY c.customer_unique_id
        ) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
),
first_order_experience AS (
    SELECT
        customer_unique_id,
        total_orders,
        CASE
            WHEN order_delivered_customer_date
                 <= order_estimated_delivery_date
                THEN 'On time'
            ELSE 'Late'
        END AS first_delivery_status
    FROM ranked_orders
    WHERE order_number = 1
)
SELECT
    first_delivery_status,
    COUNT(*) AS customers,
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE total_orders > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct
FROM first_order_experience
GROUP BY first_delivery_status
ORDER BY repeat_customer_rate_pct DESC;