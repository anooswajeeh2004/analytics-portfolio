## Part 0

### Day 10 Trend Sentences

Olist's monthly orders increased significantly from the beginning of the dataset through 2017, showing overall growth in order volume. During 2018, the monthly order counts showed fluctuations, so the monthly changes should be considered when interpreting the overall trend.

### Initial Investigation

The monthly order count dropped from 6,512 in August 2018 to only 16 in September 2018, representing a decrease of approximately 99.8%.

My initial guess is that the data may be incomplete or missing some orders near the end of the dataset. However, this is only a hypothesis and needs to be checked before reaching a conclusion.

### Investigation Checklist

The investigation will follow five checks in order:

1. The data: check for missing or incorrect records.
2. The calendar: check months, weekdays, weekends, and holidays.
3. The segments: identify whether the drop affected one group or all groups.
4. The mix or the rate: determine whether the distribution or the rates changed.
5. A business reason: investigate possible business causes and support them with evidence.

### Business Answer

I cannot conclude that sales stopped or recommend cutting costs based only on this chart. I need to check the data and calendar first, then investigate the segments and rates before identifying a possible business reason.

## Part 1 — Is the data broken or missing?

### Investigation

- Retrieved all orders placed from September 2018 onward and joined them with their review dates.
- Checked the order statuses and compared purchase dates with review dates.
- Found 20 records after August 2018. Nineteen were canceled, and nineteen had review dates earlier than their purchase dates. All 20 records were either canceled or had a review date before the purchase date, indicating that they were not genuine sales.
- Retrieved orders placed during July and August 2018 and calculated the delivery duration in days.
- Grouped orders by purchase date to compare the daily order count and average delivery duration.
- Observed that daily orders decreased significantly near the end of August. At the same time, average delivery duration became shorter, suggesting that slower orders were missing.
- Compared the August daily figures with July's averages. July had 203.0 orders per day and an average delivery duration of 9.0 days.
- Created a chart showing the daily order count and average delivery duration near the end of August. Saved it as `day-20-august.png`.
- Checked the latest dates in the orders and reviews tables. The newest order was dated October 17, 2018, while the newest review was dated August 31, 2018.
- Checked the time between delivery and review creation. Most reviews for July orders were created one day after delivery.

### Findings

The sharp decline at the end of August was caused by incomplete data rather than a confirmed stop in business activity. The data appears to include orders only after reviews were available, which caused slower deliveries near the end of August to be missing.

September's 20 records were not genuine sales. August was also incomplete because its final days were missing most of their orders. Therefore, July 2018 was identified as the last complete month for this analysis.

### Exercise 1.a — Early Monthly Orders

The monthly order counts were:

| Month   | Orders |
| ------- | -----: |
| 2016-09 |      4 |
| 2016-10 |    324 |
| 2016-11 |      0 |
| 2016-12 |      1 |
| 2017-01 |    800 |

Comparing January 2017 (800 orders) with January 2018 (7,269 orders) gives approximately 808.6% growth. However, this is not a fair growth comparison because the starting period may have incomplete data. A very small starting number can make percentage growth appear much larger than the actual business growth.

### Exercise 1.b — AOV Before August 20

Using the Day 18 AOV definition:

| Period            |   GMV (R$) | Orders | AOV (R$) |
| ----------------- | ---------: | -----: | -------: |
| July 2018         | 878,044.27 |  6,233 |   140.87 |
| August 1–19, 2018 | 711,907.85 |  5,247 |   135.68 |

The AOV decreased by 3.69% compared with July. This is smaller than the 6.15% decrease calculated for the full month of August. Therefore, part of the original decline was related to incomplete data near the end of August, although a 3.69% decrease remained.

### Business Answer

Olist's sales did not actually stop in September 2018. The sharp decline was mainly caused by incomplete data near the end of August, so July 2018 should be used as the last complete month. The company should investigate data completeness before making cost-cutting decisions based on this chart.

## Part 2 — Is it the Calendar?

### Investigation

I investigated whether changes in order volume could be explained by calendar differences rather than an actual business decline.

First, I compared the monthly order counts from January to July 2018 and calculated the average number of orders per day.

February had 6,728 orders, compared with 7,269 in January, which represents a 7.4% decrease in the monthly total. However, February had only 28 days, compared with 31 days in January.

After calculating the daily averages, February had 240.3 orders per day, while January had 234.5. This means February actually had approximately 2.5% more orders per day.

Next, I examined the weekly order counts around Black Friday in November 2017. The week starting November 20 had 3,008 orders. The following week decreased to 2,098 orders, but it still had 59.8% more orders than the week starting November 13. This showed that the decrease followed an unusually high sales period.

I also calculated the average order volume for each weekday between January and July 2018. Monday had the highest average, with 257.0 orders, while Saturday had the lowest, with 169.7 orders. Saturday had approximately 34.0% fewer orders than Monday.

Finally, I checked Mondays around Christmas and New Year by joining the orders table with the holidays table. Christmas Day had 90 orders, and New Year's Day had 74 orders, compared with 209 to 337 orders on the other Mondays in that period.

### Exercise 2.a — Year-over-Year Monthly Growth

I compared the monthly order counts from January to July 2018 with the same months in 2017.

| Month    | 2017 Orders | 2018 Orders | Growth |
| -------- | ----------: | ----------: | -----: |
| January  |         800 |       7,269 | 808.6% |
| February |       1,780 |       6,728 | 278.0% |
| March    |       2,682 |       7,211 | 168.9% |
| April    |       2,404 |       6,939 | 188.6% |
| May      |       3,700 |       6,873 |  85.8% |
| June     |       3,245 |       6,167 |  90.0% |
| July     |       4,026 |       6,292 |  56.3% |

July had the lowest growth rate, at 56.3%.

January had the highest growth rate, at 808.6%, mainly because January 2017 had a very low starting number of 800 orders. This small starting value made the percentage increase appear unusually large.

### Business Answer

February did not experience an actual decrease in daily order volume. Although its total orders were 7.4% lower than January, it had approximately 2.5% more orders per day because it had fewer days.

A discount campaign should not be started based on this monthly comparison alone. The calendar effect should be considered before making a business decision.

### Main Finding

Calendar differences can create misleading changes in order counts. Monthly totals, weekly totals, weekdays, and holidays should be compared fairly before concluding that the business has experienced a decline.

## Part 3 — Which Segment Dropped?

### Investigation

Compared weekly orders from April 30 to June 17, 2018. Orders decreased from 1,837 in the week of May 14 to 954 in the week of May 21, representing a 48.1% decline.

Prepared order-level data for the two weeks, including:

- Customer state.
- First item's product category.
- Customer type (new or returning).

Used a CTE to identify each customer's first purchase and classify orders as new or returning. Kept only the first item in each order to avoid duplicate order rows.

The data checks returned 2,791 rows and 2,791 unique orders. Both weeks had orders on all seven days.

### Calendar Check

Checked `clean.holidays` for May and June 2018. The holidays found were May 1 (Dia do trabalho) and May 31 (Corpus Christi). Neither occurred during the week of May 21, so a public holiday did not explain the decrease.

### Segment Analysis

Compared the two weeks across states:

- All six major states showed decreases, ranging from 39.7% to 63.5%.

Compared product categories:

- All six major categories showed decreases, ranging from 33.9% to 59.5%.

Compared customer types:

- New customer orders decreased from 1,782 to 909 (-49.0%).
- Returning customer orders decreased from 55 to 45 (-18.2%).

The largest decrease was among new customers.

### Exercise 3.a — Active Sellers

Counted distinct sellers who sold at least one item in each week.

| Week       | Active Sellers |
| ---------- | -------------: |
| 2018-05-14 |            642 |
| 2018-05-21 |            429 |

The number of active sellers decreased by 33.2%, from 642 to 429.

### Business Finding

The decrease affected multiple states, product categories, new customers, and seller activity. It was not limited to one segment.

A truck drivers' strike began across Brazil on May 21, 2018, due to rising diesel costs and caused road blockages in many states. The timing matches the decrease in orders, which started to recover in the following weeks.

The evidence suggests that the strike was a likely reason for the temporary marketplace-wide disruption.

## Part 4 — The Mix or the Rate?

### Monthly Late Order Rate

Selected delivered orders from January to July 2018 and calculated the percentage of orders delivered after their estimated delivery date.

March had the highest late order rate at 19.0%, compared with 5.7% in January.

### Late Rate by State

Created a pivot table to calculate the late order rate for each state in each month.

Focused on the five states with the most orders: SP, RJ, MG, RS, and PR.

All five states had higher late rates in February and March. For example, Rio de Janeiro increased from 13.1% in January to 34.5% in March, while São Paulo increased from 3.4% to 9.4%.

### Order Mix by State

Used `pd.crosstab()` with `normalize="columns"` to calculate each state's share of total orders in each month.

The distribution of orders across the five major states changed very little between January and March. São Paulo represented 42.1% of orders in January and 42.4% in March.

### Weighted Average — Testing the Mix Effect

Compared March's actual late rate with a weighted calculation using January's state mix and March's state-level late rates.

Both results were 19.0%. This showed that the change in order mix did not explain the increase in late deliveries. The late rates increased within the states themselves.

### Late Rate Chart

Created a line chart showing the late order rates for the five major states from January to March 2018.

The chart showed that late delivery rates increased across all five states, especially in February and March. Saved the chart as `day-20-late.png` in the figures folder.

### Delivery Time by Shipping Stage

Filtered the orders to include records with valid date sequences and calculated three average durations:

- `seller_days`: time from purchase to handover to the carrier.
- `carrier_days`: time from carrier handover to customer delivery.
- `promised`: time between purchase and the estimated delivery date.

From January to March:

- Seller time decreased slightly from 3.6 to 3.3 days.
- Carrier time increased from 10.5 to 13.0 days.
- Promised delivery time decreased from 26.9 to 22.7 days.

This suggests that slower carrier delivery and shorter promised delivery times contributed to the higher late rate. The data does not establish the exact operational cause.

### Exercise 4.a — June 2018 Late Delivery Rate

Compared June's actual late rate with a weighted calculation using May's state mix and June's state-level late rates.

Both results were 1.2%, showing that the change in state mix did not explain the decrease.

Compared with May:

- Late rate decreased from 6.6% to 1.2%.
- Carrier delivery time decreased from 8.7 to 6.7 days.
- Promised delivery time increased from 23.5 to 28.4 days.

The lower late rate in June is consistent with faster carrier delivery and a longer promised delivery period.

### Business Finding

The operations team's explanation was not supported by the state mix comparison. The distribution of orders across states remained almost unchanged, while late rates increased within the major states.

The data suggests that the increase in late deliveries from January to March was related to longer carrier delivery times and shorter promised delivery periods. In June, the carrier stage became faster and the promised period became longer, which is consistent with the decrease in late deliveries.
