-- Warm-up 20:
-- What percent of all orders were placed on a Saturday or a Sunday?
-- Round to 1 decimal.
SELECT
  ROUND(
    100.0 * COUNT(*) FILTER (
      WHERE
        EXTRACT(ISODOW
          FROM
            order_purchase_timestamp) IN (6, 7)
    ) / COUNT(*),
    1
  ) AS weekend_orders_percentage
FROM
  clean.orders;
--  Result:
--	weekend_orders_percentage
--	23.0