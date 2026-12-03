# Day 19 — Cohorts and Retention

## Part 0 — One Person, Two IDs

I learned the difference between `customer_id` and `customer_unique_id` in the Olist dataset. The `customer_id` can change between orders made by the same person, while `customer_unique_id` remains consistent. I used both identifiers to calculate the repeat-customer percentage and found that using `customer_id` incorrectly gives 0%, while `customer_unique_id` shows a repeat-customer rate of 3.04%. This demonstrated why choosing the correct customer identifier is important when analyzing customer behavior.

**Exercise 0.a Results:**

- Customers who placed exactly 2 orders: 2,651.
- Customers who placed 3 or more orders: 236.
- Total returning customers: 2,887.

The results show that most returning customers placed exactly two orders, while a smaller group placed three or more orders.

## Part 1 — A Cohort Table for Olist

### 1. Assigning Customers to Cohorts

We used `customer_unique_id` to identify each customer's first purchase month. We created the following columns:

- `month_index`: Converts each purchase date into a numerical month index using the year and month.
- `first_index`: Stores the first purchase month index for each customer using `groupby()` and `transform("min")`.
- `months_since`: Calculates the number of months between each order and the customer's first purchase.
- `cohort`: Stores the month of each customer's first purchase as a monthly period.

We checked customer `011575986092c30523ecb71ff10cb473` as an example. The customer first purchased on February 17, 2018, and returned on April 18, 2018. Both orders belong to the February 2018 cohort, and the second order has `months_since = 2`.

### 2. Building the Cohort Table

We used `pivot_table()` to count unique customers in each cohort for every month since their first purchase. We then calculated retention percentages by dividing each month's customer count by the original cohort size (month 0) and multiplying by 100.

The table showed very low repeat-purchase rates. For example, the January 2017 cohort had a month-1 retention rate of 0.40%.

### 3. Checking the Maximum Retention

We checked all cohorts from January 2017 onward, excluding the first purchase month. The highest retention percentage in any later month was **0.71%**.

The 2016 cohorts were excluded from this comparison because they contained only 2, 290, and 1 customers. Such small groups can produce unstable retention percentages when only one or two customers return.

### 4. Exercise 1.a — Multiple Orders in the First Purchase Month

We grouped orders by `customer_unique_id` and calculated the number of distinct orders for each customer. We also checked whether all their `months_since` values were equal to zero.

The exercise result was:

- Customers with 2 or more orders, all within their first purchase month: **1,157**.

These customers placed multiple orders, but none of those orders occurred in a later month.

### 5. Business Finding

Olist has very low customer retention after the first purchase. The highest retention rate in any later month was only 0.71% for cohorts from 2017 onward. Therefore, the available data does not show a meaningful month-by-month retention trend, and the business should investigate why so few customers return to make additional purchases.

## Part 2 — A Shop Whose Customers Come Back

### 1. Loading and Inspecting the Data

We loaded both sheets from `online_retail_II.xlsx` using `pd.read_excel()` with `sheet_name=None`.

- Year 2009-2010: 525,461 rows.
- Year 2010-2011: 541,910 rows.

We inspected the first three rows and confirmed that each row represents one product within an invoice, rather than one complete order.

### 2. Checking the Date Overlap

We checked the date ranges of both sheets and found that the first sheet ends on December 9, 2010, while the second starts on December 1, 2010.

Both sheets contain 22,523 rows within the overlapping period from December 1 to December 9, 2010. Keeping both copies would count the same sales twice and inflate the dataset.

### 3. Combining the Sheets

We removed the overlapping dates from the first sheet by keeping only records before December 1, 2010, then combined those records with the complete second sheet using `pd.concat()`.

The combined dataset contained 1,044,848 rows and was saved as `data/work/online_retail.csv` for faster access in later analysis.

### 4. Data Quality Checks

We checked the dataset for records that could not reliably represent valid customer purchases:

- 22.5% of rows had missing Customer IDs.
- 19,165 rows had invoice numbers starting with `C`, indicating cancellations.
- 25,193 rows had zero or negative quantities or prices.

We filtered out these records, kept customers with known IDs, converted Customer IDs to integers, and excluded December 2011 because it was an incomplete month in the dataset.

The resulting sales dataset contained:

- 773,740 sales rows.
- 5,850 unique customers.
- 71.8% of customers had purchased on two or more different invoices.

### 5. Exercise 2.a — Duplicate Rows

We used `retail.duplicated().sum()` to identify **11,812 fully duplicated rows**.

We inspected sample records and found identical product entries within the same invoice, with matching product codes, quantities, prices, dates, and customer IDs.

We decided to remove exact duplicate rows using `drop_duplicates()`, keeping one copy of each record. This prevents identical records from being counted more than once and inflating sales figures.

### 6. Business Finding

The UK shop data can be used to identify returning customers because it contains Customer IDs and invoice numbers. After cleaning the data, 71.8% of the 5,850 identified customers had at least two different invoices, compared with 3.04% repeat customers in Olist. This makes the UK shop dataset more suitable for analyzing repeat purchasing and customer retention.

## Part 3 — The Shop's Cohort Table

### 1. Inspecting an Individual Customer

We inspected customer `12399` to identify the months in which they made purchases. The customer first purchased in March 2010 and belonged to the March 2010 cohort. Their later purchases occurred 4, 8, 12, 14, 15, and 17 months after the first purchase.

### 2. Building the Cohort Table

We added four columns to the `sales` DataFrame:

- `month_index`: Converts each invoice date into a numerical month index.
- `first_index`: Stores each customer's first purchase month index.
- `months_since`: Calculates the number of months since the customer's first purchase.
- `cohort`: Stores the month of the customer's first purchase.

We then used `pivot_table()` with `nunique` to count unique customers in each cohort for every month since their first purchase. We calculated retention percentages by dividing each month's customer count by the original cohort size.

### 3. Calculating Average Month-1 Retention

We calculated the average retention rate for month 1, excluding the December 2009 cohort because the dataset starts in that month and may include existing customers rather than only new customers.

The resulting average month-1 retention rate was **20.8%**.

### 4. Visualizing Customer Retention

We selected the 12 cohorts from January to December 2010 and plotted their retention rates as separate gray lines. We also calculated and plotted the average retention rate as a thicker black line.

The chart shows that the average retention rate decreases from approximately 19% in month 1 to approximately 13% in month 10. The chart was saved as `reports/figures/day-19-retention.png`.

### 5. Recent Cohorts

We inspected the latest rows of the retention table. Recent cohorts have fewer available months for measurement because the dataset ends in November 2011. Empty values in later months represent periods not covered by the available data, rather than zero retention.

### 6. Exercise 3.a — December 2010 Cohort

We inspected the purchase dates of the December 2010 cohort:

- Earliest purchase: December 1, 2010, at 12:36.
- Latest purchase: November 30, 2011, at 13:50.
- Month-1 retention: **9.2%**.

A possible explanation is seasonal purchasing. December includes the Christmas shopping season, when customers may purchase gifts and seasonal products for a specific occasion. After the holiday season ends, some of these customers may have less reason to purchase again in January.

### 7. Business Finding

On average, 20.8% of new customers returned to purchase in the month following their first purchase. The average retention rate then declined over the following months, reaching approximately 13% by month 10. The December 2010 cohort had an especially low month-1 retention rate of 9.2%, possibly because many purchases were related to the Christmas season.

## Part 4 — What "Active" Means

### 1. Checking Individual Customers

We grouped sales by `Customer ID` and used `max()` to find each customer's latest purchase date. We inspected customers `12356` and `12348` to understand how their activity status changes depending on the selected time window.

Customer `12356` last purchased on November 17, 2011, while customer `12348` last purchased on September 25, 2011. This showed that a customer can be considered active under a 90-day definition but inactive under a 7-day or 30-day definition.

### 2. Creating the Active Customers Function

We created an `active_customers()` function that accepts the sales DataFrame, a reference date, and a number of days.

The function:

- Uses `Timestamp` and `Timedelta` to calculate the beginning and end of the time window.
- Filters sales to include purchases within that period.
- Uses `nunique()` to count unique customers without counting the same customer more than once.

For November 30, 2011, the results were:

| Time Window  | Active Customers |
| ------------ | ---------------: |
| Last 7 days  |              476 |
| Last 30 days |            1,664 |
| Last 90 days |            2,840 |

### 3. Comparing Monthly Active Customers

We calculated active customer counts at the end of each month from January 2010 to November 2011 using 7-day, 30-day, and 90-day windows.

We stored the results in a DataFrame called `active` and created a line chart comparing the three definitions over time. The chart was saved as `reports/figures/day-19-active.png`.

The 7-day count showed short-term changes and dropped to zero at the end of December 2010 because the shop had no sales during the final week of that year. The 30-day count highlighted monthly activity, while the 90-day count changed more gradually because it covered a longer period.

The three definitions are not interchangeable. A weekly meeting may use a 7-day window, while monthly and quarterly reports may use 30-day and 90-day windows respectively.

### 4. Exercise 4.a — Comparing November 2010 and November 2011

We compared the 30-day active customer counts at the end of November in both years:

| Date              | Active Customers (30 days) |
| ----------------- | -------------------------: |
| November 30, 2010 |                      1,607 |
| November 30, 2011 |                      1,664 |

The number of active customers increased by **57**, representing approximately **3.5% growth**.

### 5. Business Finding

At the end of November 2011, the shop had 476 active customers using a 7-day window, 1,664 using a 30-day window, and 2,840 using a 90-day window.

The 30-day active customer count increased by approximately 3.5% compared with November 2010. This indicates modest growth in the number of recently active customers, although it does not by itself prove that revenue or profit increased.

The active customer count should always be reported together with its time window because different definitions produce different results.

## Part 5 — RFM: Who to Bring Back

### 1. Understanding RFM

We used RFM analysis to evaluate customers based on three measurements:

- **Recency (R):** The number of days since the customer's last purchase. A lower value is better.
- **Frequency (F):** The number of unique invoices for each customer. A higher value indicates more frequent purchases.
- **Monetary (M):** The total amount spent by each customer. A higher value indicates greater spending.

We used December 1, 2011, as the reference date for this analysis.

### 2. Calculating RFM Values

We created an `amount` column by multiplying `Quantity` by `Price`.

We then grouped the sales data by `Customer ID` and calculated:

- `last`: The latest invoice date for each customer.
- `frequency`: The number of unique invoices using `nunique()`.
- `money`: The total spending using `sum()`.

We calculated `recency` by subtracting each customer's last purchase date from the reference date and extracting the number of full days using `.dt.days`.

For customer `12347`, the results were:

- Recency: 30 days.
- Frequency: 7 invoices.
- Monetary: £4,696.71.

### 3. Assigning RFM Scores

We used `pd.qcut()` to divide customers into five groups and assign scores from 1 to 5 for each RFM measurement.

- Recency scores were assigned in reverse order because fewer days since the last purchase indicate a better result.
- Frequency scores were calculated using `rank(method="first")` before applying `qcut()` to handle customers with identical invoice counts.
- Monetary scores were assigned according to total customer spending.

Customer `12347` received the following scores:

- R = 4
- F = 4
- M = 5

### 4. Creating Customer Segments

We divided customers into three segments based on their RFM scores:

- **Champions:** Customers with R and F scores of 4 or higher.
- **At risk:** Customers with an R score of 2 or lower and an F score of 4 or higher.
- **Others:** All remaining customers.

The resulting customer counts were:

| Segment   | Customers |
| --------- | --------: |
| Champions |     1,452 |
| At risk   |       360 |
| Others    |     4,038 |

### 5. Exercise 5.a — Champions' Share of Total Spending

We calculated the total spending of Champions and divided it by the total spending of all customers.

The result showed that Champions contributed **69.5% of total customer spending**.

### 6. Business Finding

The analysis identified 360 At risk customers who previously purchased frequently but have not purchased recently. These customers should receive targeted coupons or re-engagement campaigns to encourage them to return.

Champions should receive special attention to maintain their loyalty because the 1,452 customers in this segment account for 69.5% of total customer spending. Therefore, marketing should prioritize bringing back At risk customers while also protecting the relationship with Champions.

## Errors and Issues

### 1. Missing WORK Path

The Day 19 notebook needed to import `WORK` from `analytics.paths`, but the variable was not defined in the file. I added `WORK = PROJECT_ROOT / "data" / "work"` to `paths.py`. This resolved the missing import and allowed the notebook to use the correct working directory.

### 2. Duplicate Rows in Online Retail Data

The duplicate check using `retail.duplicated().sum()` returned 11,812 rows. I used `drop_duplicates()` to remove exact duplicate rows while keeping one copy of each record. This highlighted the importance of checking data quality before performing analysis.
