/* ============================================================
   SALES ANALYTICS — SQL ANALYSIS
   Answers the business questions defined in Business_Questions.md
   Dialect: ANSI SQL / PostgreSQL-style (window functions, CTEs)

   Assumed schema:
     customers(customer_id, customer_name, segment, region, signup_date)
     products(product_id, product_name, category, unit_cost, unit_price)
     orders(order_id, customer_id, order_date, region, discount_pct, status)
     order_items(order_item_id, order_id, product_id, quantity, unit_price)
   ============================================================ */


/* ------------------------------------------------------------
   BQ1: Monthly revenue & order volume trend
------------------------------------------------------------ */
SELECT
    DATE_TRUNC('month', o.order_date)                       AS order_month,
    COUNT(DISTINCT o.order_id)                               AS total_orders,
    SUM(oi.quantity * oi.unit_price)                         AS total_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price)
          / NULLIF(COUNT(DISTINCT o.order_id), 0), 2)        AS avg_order_value,
    ROUND(
      (SUM(oi.quantity * oi.unit_price)
        - LAG(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY DATE_TRUNC('month', o.order_date)))
      / NULLIF(LAG(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY DATE_TRUNC('month', o.order_date)), 0) * 100
    , 1)                                                      AS revenue_mom_growth_pct
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY order_month;


/* ------------------------------------------------------------
   BQ2: Revenue by region, current vs. prior quarter
------------------------------------------------------------ */
WITH quarterly_region AS (
    SELECT
        o.region,
        DATE_TRUNC('quarter', o.order_date)          AS order_quarter,
        SUM(oi.quantity * oi.unit_price)              AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.region, DATE_TRUNC('quarter', o.order_date)
)
SELECT
    region,
    order_quarter,
    revenue,
    LAG(revenue) OVER (PARTITION BY region ORDER BY order_quarter)         AS prior_quarter_revenue,
    ROUND(
      (revenue - LAG(revenue) OVER (PARTITION BY region ORDER BY order_quarter))
      / NULLIF(LAG(revenue) OVER (PARTITION BY region ORDER BY order_quarter), 0) * 100
    , 1)                                                                    AS qoq_growth_pct
FROM quarterly_region
ORDER BY region, order_quarter;


/* ------------------------------------------------------------
   BQ3: Top product categories & SKUs by revenue and margin
------------------------------------------------------------ */
SELECT
    p.category,
    p.product_name,
    SUM(oi.quantity)                                          AS units_sold,
    SUM(oi.quantity * oi.unit_price)                          AS revenue,
    SUM(oi.quantity * (oi.unit_price - p.unit_cost))          AS gross_margin,
    ROUND(
      SUM(oi.quantity * (oi.unit_price - p.unit_cost))
      / NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100
    , 1)                                                        AS margin_pct,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS revenue_rank
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o   ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY p.category, p.product_name
ORDER BY revenue DESC
LIMIT 20;


/* ------------------------------------------------------------
   BQ4: Revenue concentration — share from top 10% of customers
------------------------------------------------------------ */
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price)                AS customer_total_revenue
    FROM customers c
    JOIN orders o       ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id   = o.order_id
    WHERE o.status = 'completed'
    GROUP BY c.customer_id, c.customer_name
),
ranked AS (
    SELECT
        *,
        NTILE(10) OVER (ORDER BY customer_total_revenue DESC) AS decile
    FROM customer_revenue
)
SELECT
    SUM(CASE WHEN decile = 1 THEN customer_total_revenue ELSE 0 END)                    AS top_10pct_revenue,
    SUM(customer_total_revenue)                                                          AS total_revenue,
    ROUND(
      SUM(CASE WHEN decile = 1 THEN customer_total_revenue ELSE 0 END)
      / NULLIF(SUM(customer_total_revenue), 0) * 100
    , 1)                                                                                  AS top_10pct_share_of_revenue_pct
FROM ranked;


/* ------------------------------------------------------------
   BQ5: Average order value by region and customer segment
------------------------------------------------------------ */
SELECT
    o.region,
    c.segment,
    COUNT(DISTINCT o.order_id)                        AS total_orders,
    SUM(oi.quantity * oi.unit_price)                  AS total_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price)
          / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS avg_order_value
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
WHERE o.status = 'completed'
GROUP BY o.region, c.segment
ORDER BY avg_order_value DESC;


/* ------------------------------------------------------------
   BQ6: Discounted vs. non-discounted order performance
------------------------------------------------------------ */
SELECT
    CASE WHEN o.discount_pct > 0 THEN 'Discounted' ELSE 'Full Price' END AS order_type,
    COUNT(DISTINCT o.order_id)                                            AS total_orders,
    SUM(oi.quantity)                                                      AS total_units,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct))               AS net_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct))
          / NULLIF(COUNT(DISTINCT o.order_id), 0), 2)                     AS avg_net_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY CASE WHEN o.discount_pct > 0 THEN 'Discounted' ELSE 'Full Price' END;


/* ------------------------------------------------------------
   BQ7: Top 10 customers by revenue + order frequency trend flag
------------------------------------------------------------ */
WITH customer_activity AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price)                                          AS total_revenue,
        COUNT(DISTINCT o.order_id)                                                 AS total_orders,
        COUNT(DISTINCT CASE WHEN o.order_date >= CURRENT_DATE - INTERVAL '90 days'
                             THEN o.order_id END)                                  AS orders_last_90_days,
        COUNT(DISTINCT CASE WHEN o.order_date BETWEEN CURRENT_DATE - INTERVAL '180 days'
                             AND CURRENT_DATE - INTERVAL '91 days'
                             THEN o.order_id END)                                  AS orders_prior_90_days
    FROM customers c
    JOIN orders o       ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id   = o.order_id
    WHERE o.status = 'completed'
    GROUP BY c.customer_id, c.customer_name
)
SELECT
    customer_id,
    customer_name,
    total_revenue,
    total_orders,
    orders_last_90_days,
    orders_prior_90_days,
    CASE
        WHEN orders_last_90_days < orders_prior_90_days THEN 'At Risk — Declining Frequency'
        WHEN orders_last_90_days = 0 THEN 'Inactive'
        ELSE 'Stable / Growing'
    END AS account_health_flag
FROM customer_activity
ORDER BY total_revenue DESC
LIMIT 10;
