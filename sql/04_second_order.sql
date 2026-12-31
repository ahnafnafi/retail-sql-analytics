-- When does a second order happen, if it happens? Only customers we can watch for a full 180 days are counted.
-- December 2010 is left out: the data starts there, so most of its "first" orders are from existing customers.
WITH d AS (SELECT DISTINCT customer_id, DATE(invoice_ts) AS day FROM sales WHERE customer_id IS NOT NULL AND quantity > 0),
     r AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) AS n,
                  LEAD(day) OVER (PARTITION BY customer_id ORDER BY day) AS next_day FROM d),
     f AS (SELECT customer_id, JULIANDAY(next_day) - JULIANDAY(day) AS gap FROM r
           WHERE n = 1 AND day >= '2011-01-01' AND JULIANDAY(day) <= (SELECT JULIANDAY(MAX(DATE(invoice_ts))) - 180 FROM sales))
SELECT COUNT(*) AS new_customers, ROUND(100.0 * AVG(COALESCE(gap <= 30, 0)), 1) AS back_in_30d_pct, ROUND(100.0 * AVG(COALESCE(gap <= 90, 0)), 1) AS back_in_90d_pct,
       ROUND(100.0 * AVG(COALESCE(gap <= 180, 0)), 1) AS back_in_180d_pct FROM f;
