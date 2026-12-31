-- Of customers who first bought in month X, how many bought again N months later?
-- Careful with cohort 2010-12: the data starts there, so it is mostly EXISTING customers, not new ones.
WITH orders AS (SELECT DISTINCT customer_id, month, CAST(SUBSTR(month, 1, 4) AS INT) * 12 + CAST(SUBSTR(month, 6, 2) AS INT) AS m
                FROM sales WHERE customer_id IS NOT NULL AND quantity > 0),
     firsts AS (SELECT customer_id, MIN(m) AS m0, MIN(month) AS cohort FROM orders GROUP BY customer_id),
     sizes AS (SELECT cohort, COUNT(*) AS size FROM firsts GROUP BY cohort)
SELECT f.cohort, s.size, o.m - f.m0 AS months_later, COUNT(*) AS active, ROUND(100.0 * COUNT(*) / s.size, 1) AS retained_pct
FROM orders o JOIN firsts f USING (customer_id) JOIN sizes s ON s.cohort = f.cohort
GROUP BY f.cohort, months_later ORDER BY f.cohort, months_later;
