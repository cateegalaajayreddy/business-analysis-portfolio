/* ============================================================
   CUSTOMER RETENTION — SQL ANALYSIS
   Tests hypotheses defined in Business_Problem.md
   Dialect: ANSI SQL / PostgreSQL-style (window functions, CTEs)

   Assumed schema:
     customers(customer_id, signup_date, acquisition_channel, plan_tier)
     subscriptions(subscription_id, customer_id, start_date, end_date,
                    status, monthly_price, cancel_reason)
     usage_events(event_id, customer_id, event_date, event_type)
     onboarding_actions(customer_id, action_name, completed_date)
     support_tickets(ticket_id, customer_id, opened_date, resolved_date, status)
     payments(payment_id, customer_id, payment_date, amount, status)  -- status: succeeded/failed
   ============================================================ */


/* ------------------------------------------------------------
   1. Monthly cohort retention table
   Rows = signup cohort month, Columns = months since signup
------------------------------------------------------------ */
WITH cohorts AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', signup_date) AS cohort_month
    FROM customers
),
activity AS (
    SELECT
        c.customer_id,
        c.cohort_month,
        DATE_TRUNC('month', s.start_date)                                          AS active_month,
        (EXTRACT(YEAR FROM s.start_date) - EXTRACT(YEAR FROM c.cohort_month)) * 12
          + (EXTRACT(MONTH FROM s.start_date) - EXTRACT(MONTH FROM c.cohort_month)) AS months_since_signup
    FROM cohorts c
    JOIN subscriptions s ON s.customer_id = c.customer_id
    WHERE s.status = 'active'
)
SELECT
    cohort_month,
    months_since_signup,
    COUNT(DISTINCT customer_id) AS active_customers
FROM activity
GROUP BY cohort_month, months_since_signup
ORDER BY cohort_month, months_since_signup;


/* ------------------------------------------------------------
   2. Overall monthly churn rate trend
------------------------------------------------------------ */
WITH monthly_base AS (
    SELECT
        DATE_TRUNC('month', s.start_date) AS report_month,
        COUNT(DISTINCT s.customer_id)     AS active_at_start
    FROM subscriptions s
    GROUP BY DATE_TRUNC('month', s.start_date)
),
monthly_churn AS (
    SELECT
        DATE_TRUNC('month', s.end_date) AS report_month,
        COUNT(DISTINCT s.customer_id)   AS churned_customers
    FROM subscriptions s
    WHERE s.status = 'cancelled'
    GROUP BY DATE_TRUNC('month', s.end_date)
)
SELECT
    b.report_month,
    b.active_at_start,
    COALESCE(c.churned_customers, 0)                                     AS churned_customers,
    ROUND(COALESCE(c.churned_customers, 0) * 100.0
          / NULLIF(b.active_at_start, 0), 2)                             AS churn_rate_pct
FROM monthly_base b
LEFT JOIN monthly_churn c ON c.report_month = b.report_month
ORDER BY b.report_month;


/* ------------------------------------------------------------
   3. H1 — Onboarding completion vs. churn
------------------------------------------------------------ */
WITH onboarding_status AS (
    SELECT
        c.customer_id,
        CASE WHEN COUNT(oa.action_name) FILTER (
                WHERE oa.completed_date <= c.signup_date + INTERVAL '14 days'
             ) >= 3   -- assume 3 key actions define "onboarded"
             THEN 'Completed Onboarding'
             ELSE 'Incomplete Onboarding'
        END AS onboarding_status
    FROM customers c
    LEFT JOIN onboarding_actions oa ON oa.customer_id = c.customer_id
    GROUP BY c.customer_id, c.signup_date
),
outcomes AS (
    SELECT
        os.customer_id,
        os.onboarding_status,
        CASE WHEN s.status = 'cancelled' THEN 1 ELSE 0 END AS churned
    FROM onboarding_status os
    JOIN subscriptions s ON s.customer_id = os.customer_id
)
SELECT
    onboarding_status,
    COUNT(*)                                        AS customers,
    SUM(churned)                                     AS churned_customers,
    ROUND(SUM(churned) * 100.0 / COUNT(*), 2)        AS churn_rate_pct
FROM outcomes
GROUP BY onboarding_status;


/* ------------------------------------------------------------
   4. H2 — Usage decay in the 30 days before renewal/cancellation
------------------------------------------------------------ */
WITH last_period_usage AS (
    SELECT
        s.customer_id,
        s.status,
        COUNT(ue.event_id) FILTER (
            WHERE ue.event_date BETWEEN s.end_date - INTERVAL '30 days' AND s.end_date
        )                                                                       AS events_last_30d,
        COUNT(ue.event_id) FILTER (
            WHERE ue.event_date BETWEEN s.end_date - INTERVAL '60 days' AND s.end_date - INTERVAL '31 days'
        )                                                                       AS events_prior_30d
    FROM subscriptions s
    LEFT JOIN usage_events ue ON ue.customer_id = s.customer_id
    GROUP BY s.customer_id, s.status, s.end_date
)
SELECT
    status,
    ROUND(AVG(events_last_30d), 1)   AS avg_events_final_30_days,
    ROUND(AVG(events_prior_30d), 1)  AS avg_events_prior_30_days,
    ROUND(
      (AVG(events_last_30d) - AVG(events_prior_30d)) / NULLIF(AVG(events_prior_30d), 0) * 100
    , 1)                              AS pct_change_in_usage
FROM last_period_usage
GROUP BY status;


/* ------------------------------------------------------------
   5. H3 — Churn rate by plan tier
------------------------------------------------------------ */
SELECT
    c.plan_tier,
    COUNT(DISTINCT s.customer_id)                                        AS total_customers,
    COUNT(DISTINCT s.customer_id) FILTER (WHERE s.status = 'cancelled')  AS churned_customers,
    ROUND(
      COUNT(DISTINCT s.customer_id) FILTER (WHERE s.status = 'cancelled') * 100.0
      / NULLIF(COUNT(DISTINCT s.customer_id), 0)
    , 2)                                                                  AS churn_rate_pct
FROM customers c
JOIN subscriptions s ON s.customer_id = c.customer_id
GROUP BY c.plan_tier
ORDER BY churn_rate_pct DESC;


/* ------------------------------------------------------------
   6. H4 — Support ticket friction vs. churn
------------------------------------------------------------ */
WITH ticket_counts AS (
    SELECT
        customer_id,
        COUNT(*) FILTER (WHERE status != 'resolved') AS unresolved_tickets
    FROM support_tickets
    GROUP BY customer_id
),
churn_flag AS (
    SELECT customer_id, MAX(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS churned
    FROM subscriptions
    GROUP BY customer_id
)
SELECT
    CASE WHEN COALESCE(tc.unresolved_tickets, 0) >= 2 THEN '2+ Unresolved Tickets'
         ELSE '0-1 Unresolved Tickets' END           AS support_friction_bucket,
    COUNT(*)                                          AS customers,
    SUM(cf.churned)                                   AS churned_customers,
    ROUND(SUM(cf.churned) * 100.0 / COUNT(*), 2)      AS churn_rate_pct
FROM churn_flag cf
LEFT JOIN ticket_counts tc ON tc.customer_id = cf.customer_id
GROUP BY CASE WHEN COALESCE(tc.unresolved_tickets, 0) >= 2 THEN '2+ Unresolved Tickets'
              ELSE '0-1 Unresolved Tickets' END;


/* ------------------------------------------------------------
   7. H5 — Failed payment recovery time vs. subsequent churn
------------------------------------------------------------ */
WITH failed_payments AS (
    SELECT
        p.customer_id,
        p.payment_date AS failed_date,
        MIN(p2.payment_date) FILTER (WHERE p2.status = 'succeeded') AS recovered_date
    FROM payments p
    LEFT JOIN payments p2
        ON p2.customer_id = p.customer_id
        AND p2.payment_date > p.payment_date
    WHERE p.status = 'failed'
    GROUP BY p.customer_id, p.payment_date
),
recovery_buckets AS (
    SELECT
        fp.customer_id,
        CASE
            WHEN recovered_date IS NULL THEN 'Never Recovered'
            WHEN recovered_date - failed_date <= 3 THEN 'Recovered within 3 days'
            ELSE 'Recovered after 3+ days'
        END AS recovery_bucket
    FROM failed_payments fp
),
churn_flag AS (
    SELECT customer_id, MAX(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS churned
    FROM subscriptions
    GROUP BY customer_id
)
SELECT
    rb.recovery_bucket,
    COUNT(*)                                     AS customers,
    SUM(cf.churned)                              AS churned_customers,
    ROUND(SUM(cf.churned) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM recovery_buckets rb
JOIN churn_flag cf ON cf.customer_id = rb.customer_id
GROUP BY rb.recovery_bucket
ORDER BY churn_rate_pct DESC;
