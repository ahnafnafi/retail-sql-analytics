-- Good customers who have gone quiet: silent for more than twice their own usual gap.
WITH d AS (SELECT DISTINCT customer_id, DATE(invoice_ts) AS day FROM sales WHERE customer_id IS NOT NULL AND quantity > 0),
     g AS (SELECT customer_id, JULIANDAY(day) - JULIANDAY(LAG(day) OVER (PARTITION BY customer_id ORDER BY day)) AS gap FROM d),
     h AS (SELECT customer_id, AVG(gap) AS usual_gap, COUNT(gap) + 1 AS order_days FROM g GROUP BY customer_id HAVING order_days >= 4),
     s AS (SELECT customer_id, SUM(revenue) AS spend, MAX(CASE WHEN quantity > 0 THEN DATE(invoice_ts) END) AS last_order FROM sales GROUP BY customer_id)
SELECT customer_id, ROUND(spend) AS spend, order_days, ROUND(usual_gap) AS usual_gap_days, last_order,
       CAST(JULIANDAY((SELECT MAX(DATE(invoice_ts)) FROM sales)) - JULIANDAY(last_order) AS INT) AS days_silent
FROM h JOIN s USING (customer_id)
WHERE days_silent > 2 * usual_gap AND days_silent > 60
ORDER BY spend DESC;
