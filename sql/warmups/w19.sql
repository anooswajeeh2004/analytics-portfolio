-- Warm-up 19
-- Question:
-- For each month from January to August 2018:
-- 1. How many delivered orders (with a delivery date) were there?
-- 2. What percentage of them were late?
-- Round the late percentage to 1 decimal place.
SELECT
  DATE_TRUNC('month', order_delivered_customer_date)::date AS delivery_month,
  COUNT(*) AS delivered_orders,
  ROUND(
    100.0 * COUNT(*) FILTER (
      WHERE
        order_delivered_customer_date > order_estimated_delivery_date
    ) / COUNT(*),
    1
  ) AS late_percentage
FROM
  clean.orders
WHERE
  order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date >= DATE '2018-01-01'
  AND order_delivered_customer_date < DATE '2018-09-01'
GROUP BY
  1
ORDER BY
  1;
-- Results:
--  delivery_month	  delivered_orders  	late_percentage
--	2018-01-01	      6597	                10.1
--	2018-02-01	      5850	                6.6
--	2018-03-01	      6825	                15.8
--	2018-04-01	      7850	                18.6
--	2018-05-01     	  7111	                6.6
--	2018-06-01	      6829	                8.4
--	2018-07-01	      5839	                1.7
--	2018-08-01	      8314 	                10.5