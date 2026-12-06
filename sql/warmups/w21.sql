-- Warm-up 21:
-- Look at 2017 and at 2018.
-- In each year, which 3 categories had the highest revenue?
-- Show the year, the position (1 to 3), the English category name and the revenue.
WITH
category_revenue AS (
  SELECT
    EXTRACT(YEAR
      FROM
        o.order_purchase_timestamp)::int AS year,
    p.category AS category,
    SUM(i.price) AS revenue
  FROM
    clean.order_items AS i
    JOIN clean.orders AS o ON i.order_id = o.order_id
    JOIN clean.products AS p ON i.product_id = p.product_id
  WHERE
    o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp < '2019-01-01'
    AND o.order_status NOT IN ('canceled', 'unavailable')
  GROUP BY
    EXTRACT(YEAR
      FROM
        o.order_purchase_timestamp),
    p.category
),
ranked_categories AS (
  SELECT
    year,
    ROW_NUMBER() OVER (
      PARTITION BY
        year
      ORDER BY
        revenue DESC
    ) AS position,
    category,
    ROUND(revenue::numeric, 2) AS revenue
  FROM
    category_revenue
)
SELECT
  year,
  position,
  category,
  revenue
FROM
  ranked_categories
WHERE
  position <= 3
ORDER BY
  year,
  position;
-- Result:
--  year	position	 category	       revenue
--	2017	1	         bed_bath_table    497970.94
--	2017	2	         watches_gifts     486519.02
--	2017	3	         health_beauty	   481142.73
--	2018	1	         health_beauty	   770002.81
--	2018	2	         watches_gifts	   708305.95
--	2018	3	         bed_bath_table	   537514.13