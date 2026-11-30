# Marketplace Metrics Specification

## GMV

- **Definition:** The sum of `price` in `clean.order_items`, for orders placed in the month, excluding `canceled` and `unavailable` orders, using `order_purchase_timestamp` in São Paulo time.
- **SQL:**
  ```sql
  SELECT to_char(o.order_purchase_timestamp, 'YYYY-MM') AS month,
         SUM(i.price) AS gmv
  FROM clean.orders AS o
  JOIN clean.order_items AS i ON i.order_id = o.order_id
  WHERE o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY month
  ORDER BY month;
  ```
- **Owner:** Finance team.
- **Known traps:** Freight is not included. The choice of included orders can change the reported GMV and even the month with the highest value.

## Net Revenue

- **Definition:** The marketplace commission (15% of item prices) minus voucher payments, for orders placed in the month, excluding `canceled` and `unavailable` orders.
- **SQL:**
  ```sql
  WITH order_values AS (
      SELECT o.order_id,
             o.order_purchase_timestamp,
             o.order_status,
             SUM(i.price) AS gmv
      FROM clean.orders AS o
      JOIN clean.order_items AS i ON i.order_id = o.order_id
      WHERE o.order_status NOT IN ('canceled', 'unavailable')
      GROUP BY o.order_id, o.order_purchase_timestamp, o.order_status
  ),
  vouchers AS (
      SELECT order_id,
             SUM(payment_value) AS voucher_value
      FROM clean.order_payments
      WHERE payment_type = 'voucher'
      GROUP BY order_id
  )
  SELECT to_char(v.order_purchase_timestamp, 'YYYY-MM') AS month,
         SUM(v.gmv * 0.15 - COALESCE(p.voucher_value, 0)) AS net_revenue
  FROM order_values AS v
  LEFT JOIN vouchers AS p ON p.order_id = v.order_id
  GROUP BY month
  ORDER BY month;
  ```
- **Owner:** Finance team.
- **Known traps:** GMV is not revenue. Most of the item value goes to sellers. Voucher payments reduce the marketplace revenue under the assumptions used in this analysis.

## Take Rate

- **Definition:** Net revenue divided by GMV for the same period and the same set of included orders.
- **SQL:**
  ```sql
  SELECT
      SUM(net_revenue) / NULLIF(SUM(gmv), 0) * 100 AS take_rate
  FROM monthly_order_metrics;
  ```
- **Owner:** Finance team.
- **Known traps:** A take rate can change because of commission, vouchers, or the orders included in the calculation. The numerator and denominator must use consistent definitions.

## AOV

- **Definition:** GMV divided by the number of distinct included orders, using item prices only and `order_purchase_timestamp` in São Paulo time.
- **SQL:**
  ```sql
  SELECT
      SUM(i.price) / COUNT(DISTINCT o.order_id) AS aov
  FROM clean.orders AS o
  JOIN clean.order_items AS i ON i.order_id = o.order_id
  WHERE o.order_status NOT IN ('canceled', 'unavailable');
  ```
- **Owner:** Business Intelligence team.
- **Known traps:** Freight is excluded. AOV can increase even when the number of orders decreases.

## Contribution Margin per Order

- **Definition:** The estimated marketplace commission on an order, minus its voucher value and estimated card payment fee, using a 15% commission and a 2.5% card fee.
- **SQL:**
  ```sql
  WITH order_values AS (
      SELECT o.order_id,
             o.order_status,
             SUM(i.price) AS gmv
      FROM clean.orders AS o
      JOIN clean.order_items AS i ON i.order_id = o.order_id
      WHERE o.order_status NOT IN ('canceled', 'unavailable')
      GROUP BY o.order_id, o.order_status
  ),
  payments AS (
      SELECT order_id,
             SUM(CASE WHEN payment_type = 'voucher'
                      THEN payment_value ELSE 0 END) AS voucher_value,
             SUM(CASE WHEN payment_type = 'credit_card'
                      THEN payment_value * 0.025 ELSE 0 END) AS card_fee
      FROM clean.order_payments
      GROUP BY order_id
  )
  SELECT v.order_id,
         v.gmv * 0.15
         - COALESCE(p.voucher_value, 0)
         - COALESCE(p.card_fee, 0) AS contribution_margin
  FROM order_values AS v
  LEFT JOIN payments AS p ON p.order_id = v.order_id;
  ```
- **Owner:** Finance team.
- **Known traps:** This is an estimate based on assumed commission and card-fee rates. It does not include every possible marketplace cost or payment method fee.

## Late Share

- **Definition:** The percentage of delivered orders whose actual delivery date was later than the estimated delivery date, comparing dates rather than timestamps.
- **SQL:**
  ```sql
  SELECT
      COUNT(*) FILTER (
          WHERE order_delivered_customer_date::date
                > order_estimated_delivery_date::date
      ) * 100.0 / NULLIF(COUNT(*), 0) AS late_share
  FROM clean.orders
  WHERE order_delivered_customer_date IS NOT NULL;
  ```
- **Owner:** Logistics and Operations team.
- **Known traps:** Compare dates rather than exact times. Include only orders that were actually delivered. This is a guardrail metric and should not get worse while other metrics improve.

## Conversion Rate

- **Definition:** The percentage of users who converted in each experiment group, calculated as the mean of the `converted` column.
- **Python:**
  ```python
  conversion_rates = (
      ab_clean.groupby("group")["converted"]
      .mean()
      .mul(100)
  )

  conversion_rates
  ```
- **Owner:** Product and Experimentation team.
- **Known traps:** Calculate the rate using unique users and a cleaned dataset. Check group assignments and sample ratio before interpreting the result.
