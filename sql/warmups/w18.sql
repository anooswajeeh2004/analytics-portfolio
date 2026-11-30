-- Warm-up 18
-- Question:
-- Look at each month from January to August 2018.
-- What was the average amount paid per order?
-- Round to 2 decimals.
-- Be careful: an order can have several payment rows.
WITH
order_payments AS (
  SELECT
    order_id,
    SUM(payment_value) AS total_paid
  FROM
    clean.order_payments
  GROUP BY
    order_id
)
SELECT
  TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS month,
  ROUND(AVG(p.total_paid)::NUMERIC, 2) AS average_paid_per_order
FROM
  clean.orders AS o
  JOIN order_payments AS p ON o.order_id = p.order_id
WHERE
  o.order_purchase_timestamp >= '2018-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY
  month
ORDER BY
  month;
-- Result:
--	month	      average_paid_per_order
--	2018-01	      153.39
--	2018-02	      147.51
--	2018-03	      160.82
--	2018-04	      167.28
--	2018-05	      167.90
--	2018-06	      166.03
--	2018-07    	  169.51
--	2018-08	      157.05