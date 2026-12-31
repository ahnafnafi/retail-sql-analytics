-- Which products sell together more than chance would suggest? (self-join; lift above 1 = more than chance)
WITH b AS (SELECT DISTINCT invoice, stock_code FROM sales WHERE quantity > 0),
     n AS (SELECT COUNT(DISTINCT invoice) AS total FROM b),
     p AS (SELECT stock_code, COUNT(*) AS orders FROM b GROUP BY stock_code HAVING orders >= 300),
     k AS (SELECT b.invoice, b.stock_code FROM b JOIN p USING (stock_code)),
     pairs AS (SELECT x.stock_code AS a, y.stock_code AS c, COUNT(*) AS together FROM k x JOIN k y ON x.invoice = y.invoice AND x.stock_code < y.stock_code
               GROUP BY a, c HAVING together >= 200),
     names AS (SELECT stock_code, MAX(description) AS name FROM sales WHERE quantity > 0 GROUP BY stock_code)
SELECT na.name AS product_a, nc.name AS product_b, together, ROUND(100.0 * together / pa.orders) AS pct_of_a_orders_with_b,
       ROUND(1.0 * together * (SELECT total FROM n) / (pa.orders * pc.orders), 1) AS lift
FROM pairs JOIN p pa ON pa.stock_code = a JOIN p pc ON pc.stock_code = c JOIN names na ON na.stock_code = a JOIN names nc ON nc.stock_code = c
ORDER BY lift DESC LIMIT 15;
