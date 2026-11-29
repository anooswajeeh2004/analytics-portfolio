-- Warm-up 17
-- Question: How many orders have an approval time more than 24 hours after their purchase?
SELECT
  COUNT(*) AS orders_approved_after_24h
FROM
  clean.orders
WHERE
  order_purchase_timestamp IS NOT NULL
  AND order_approved_at IS NOT NULL
  AND order_approved_at > order_purchase_timestamp + INTERVAL '24 hours';
-- Result:
-- orders_approved_after_24h :	17419