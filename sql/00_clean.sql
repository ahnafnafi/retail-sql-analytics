-- Build clean tables from the raw file. Every rule is written down here, in one place.
DROP TABLE IF EXISTS sales;
CREATE TABLE sales AS
WITH typed AS (
    SELECT DISTINCT                                   -- the raw file contains exact duplicate lines
           invoice, stock_code, TRIM(description) AS description,
           CAST(quantity AS INTEGER) AS quantity, invoice_ts,
           CAST(unit_price AS REAL) AS unit_price,
           CAST(NULLIF(customer_id, '') AS INTEGER) AS customer_id, country
    FROM raw_sales
)
SELECT *, ROUND(quantity * unit_price, 2) AS revenue, strftime('%Y-%m', invoice_ts) AS month
FROM typed
WHERE unit_price > 0
  AND quantity <> 0
  AND invoice NOT LIKE 'A%'                           -- bad-debt adjustments
  AND stock_code GLOB '[0-9][0-9][0-9][0-9][0-9]*';   -- real products; drops postage, fees, manual entries

-- A few huge orders were typed by mistake and cancelled in full within minutes. Remove both halves.
DROP TABLE IF EXISTS mistakes;
CREATE TABLE mistakes AS
SELECT s.invoice AS sale, c.invoice AS cancel
FROM sales s JOIN sales c
  ON c.customer_id = s.customer_id AND c.stock_code = s.stock_code AND c.quantity = -s.quantity
WHERE s.quantity > 10000;
DELETE FROM sales WHERE invoice IN (SELECT sale FROM mistakes) OR invoice IN (SELECT cancel FROM mistakes);
CREATE INDEX ix_customer ON sales(customer_id, invoice_ts);
CREATE INDEX ix_invoice ON sales(invoice);
