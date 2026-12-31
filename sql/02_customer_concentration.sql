-- How much of revenue comes from the top 10% of customers? (window functions: NTILE and running share)
WITH c AS (SELECT customer_id, SUM(revenue) AS spend FROM sales WHERE customer_id IS NOT NULL GROUP BY customer_id HAVING spend > 0),
     t AS (SELECT *, NTILE(10) OVER (ORDER BY spend DESC) AS tenth FROM c)
SELECT tenth, COUNT(*) AS customers, ROUND(AVG(spend)) AS average_spend,
       ROUND(100.0 * SUM(spend) / SUM(SUM(spend)) OVER (), 1) AS share_pct,
       ROUND(100.0 * SUM(SUM(spend)) OVER (ORDER BY tenth) / SUM(SUM(spend)) OVER (), 1) AS running_share_pct
FROM t GROUP BY tenth ORDER BY tenth;
