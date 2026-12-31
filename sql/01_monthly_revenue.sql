-- How is revenue moving month to month? (window function: LAG)
WITH m AS (SELECT month, SUM(revenue) AS net_revenue, COUNT(DISTINCT CASE WHEN quantity > 0 THEN invoice END) AS orders,
                  MAX(DATE(invoice_ts)) AS last_day FROM sales GROUP BY month)
SELECT month, ROUND(net_revenue) AS net_revenue, orders, ROUND(net_revenue / orders, 1) AS revenue_per_order,
       ROUND(100.0 * net_revenue / LAG(net_revenue) OVER (ORDER BY month) - 100, 1) AS change_pct, last_day
FROM m ORDER BY month;
