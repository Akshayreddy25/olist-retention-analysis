-- Monthly cohort retention analysis
-- Cohort month = month of the customer's first delivered order
-- Cohort index = number of months since the first purchase

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),

customer_cohorts AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
),

cohort_activity AS (
    SELECT DISTINCT
        co.customer_unique_id,
        cc.cohort_month,
        co.order_month,
        (
            EXTRACT(YEAR FROM AGE(co.order_month, cc.cohort_month)) * 12
            + EXTRACT(MONTH FROM AGE(co.order_month, cc.cohort_month))
        )::INTEGER AS cohort_index
    FROM customer_orders co
    JOIN customer_cohorts cc
        ON co.customer_unique_id = cc.customer_unique_id
),

cohort_counts AS (
    SELECT
        cohort_month,
        cohort_index,
        COUNT(DISTINCT customer_unique_id) AS active_customers
    FROM cohort_activity
    GROUP BY cohort_month, cohort_index
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
)

SELECT
    cc.cohort_month,
    cc.cohort_index,
    cc.active_customers,
    cs.cohort_size,
    ROUND(
        100.0 * cc.active_customers
        / NULLIF(cs.cohort_size, 0),
        2
    ) AS retention_rate_pct
FROM cohort_counts cc
JOIN cohort_sizes cs
    ON cc.cohort_month = cs.cohort_month
ORDER BY
    cc.cohort_month,
    cc.cohort_index;