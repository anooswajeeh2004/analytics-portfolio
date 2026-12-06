## Part 0

### What I learned

I examined the same order in `clean.order_items` and `clean.order_payments`. The order contained two items and two separate payments. This showed that the two tables have different grains: one row represents one item in `order_items`, while one row represents one payment in `order_payments`.

I learned that the application database uses a normalized structure, where information is stored in separate tables. Analysts need to join these tables to answer business questions, but different join methods, filtering rules, and date or customer definitions can produce different results.

A **star schema** provides a shared structure for analysis. It contains fact tables for business events and measures, and dimension tables for information used to filter and group results. Centralizing business rules in these tables helps analysts produce consistent numbers.

### Business Question

Analysts can get different numbers because they may use different joins, data grains, and business rules when querying the same source tables. A shared star schema provides consistent tables and centralized rules, helping everyone produce the same results for the CEO's dashboard.

## Part 1 — Fact Tables: Items and Orders

### 1. Understanding Join Duplication

Joined `clean.order_items` with `clean.order_payments` using `order_id` to examine the relationship between products and payments.

The example order contained two items and two payments, producing four rows after the join. Each payment was repeated for both items, which caused the payment total to be counted twice. This demonstrated why tables with different grains should not be joined directly before aggregation.

### 2. Creating the Mart Schema

Created the `mart` schema to store analytical tables. Also created a reusable `build()` function that drops an existing table and recreates it using a SQL query. This makes the notebook easier to rerun and helps rebuild the analytical tables consistently.

### 3. Building the Item-Level Fact Table

Created `mart.fact_order_items` with one row for each item in an order. Joined the item, order, and customer tables to include the required identifiers and purchase information.

Added a `counts_in_gmv` column to identify orders included in Gross Merchandise Value (GMV), excluding canceled and unavailable orders. Added a composite primary key using `order_id` and `order_item_id`.

Compared the source and fact tables and confirmed that both contained 112,650 rows with matching item-price totals of 13,591,643.70.

### 4. Building the Order-Level Fact Table

Created `mart.fact_orders` with one row for each order.

First, aggregated item information and payment information separately using CTEs, so each result contained one row per order before joining. Used `LEFT JOIN` to preserve orders even when they had no items or payments, and `COALESCE` to replace missing values with zero.

Added `order_id` as the primary key.

The example order contained:

- 2 items.
- Item value: 88.99.
- Freight value: 29.45.
- Payment value: 118.44.

### 5. Checking Orders Without Items

Checked how many orders had no items and how much payment they contained.

Found 775 orders with no items and total payments of R$ 162,591.95. These orders would be missing if the analysis relied only on the item-level fact table. This confirmed why separate fact tables are necessary to preserve different types of business information.

### 6. Exercise 1.a — Orders with Items but No Payment

Counted the orders that contained at least one item but had a payment value of zero, using `mart.fact_orders`.

The result was **1 order**.

## Part 2 — Dimensions: One Row for Each Thing

### 1. Inspecting Customer Records

Inspected one customer using `customer_unique_id` and found two records with different cities and states. This showed that the same person can have multiple customer records because they placed orders using different addresses.

### 2. Building Product, Seller, and Customer Dimensions

Created `dim_product` and `dim_seller` with their respective primary keys. Then created an initial `dim_customer` table using `DISTINCT`.

Adding `customer_unique_id` as a primary key failed because some customers had different city or state values across their records. This showed that removing duplicate rows does not always guarantee one row per customer.

### 3. Understanding Join Duplication

Joined the item-level fact table with the initial customer dimension. The result contained four rows instead of two because each order matched two customer records with different states.

This doubled the displayed item prices from 384.99 to 769.98, demonstrating how duplicate dimension keys can produce incorrect totals.

### 4. Counting Duplicate Customer Records

Compared the total number of customer rows with the number of unique customers. The table contained 96,219 rows but only 96,096 unique customers, resulting in 123 extra rows.

### 5. Keeping the Newest Customer Record

Rebuilt `dim_customer` using `ROW_NUMBER()` to rank each customer's records by order timestamp, from newest to oldest. Kept only the record with `position = 1`, giving each customer one city and state based on their newest order.

Added `customer_unique_id` as the primary key and confirmed that the table contained 96,096 rows.

### 6. Exercise 2.a — Top 3 Seller States

Grouped sellers by state and counted the sellers in each state using `mart.dim_seller`.

The top three states were:

- SP: 1,849 sellers.
- PR: 349 sellers.
- MG: 244 sellers.

## Part 3 — The Date Table

### 1. Checking Weekdays and Holidays

Inspected four days around Christmas 2017 by joining the orders table with the holidays table. Retrieved each day's date, weekday, holiday name, and order count. This showed how weekday and holiday information can help explain differences in daily order activity.

### 2. Creating the Date Dimension

Created `mart.dim_date` with one row for each day from September 2016 to October 2018. Added the year, month, weekday, weekend flag, holiday name, and complete-period flag.

Used `generate_series()` to create the dates automatically and added `date` as the primary key.

### 3. Comparing Date and Timestamp Joins

Compared joining the date dimension using the full order timestamp and using the date only. Joining on the timestamp matched only 1 order, while converting the timestamp to a date matched all 99,441 orders.

This demonstrated why date dimensions should be joined using date values rather than timestamps.

### 4. Calculating Average Orders by Weekday

Calculated the average number of orders for each weekday between January and July 2018. Used a `LEFT JOIN` to keep dates with no orders and divided the order count by the number of distinct dates for each weekday.

The results showed that average order activity differs across weekdays, with Saturday having the lowest average and Monday having the highest.

### 5. Exercise 3.a — Orders per Holiday

Counted the orders for each holiday in 2017 using the holidays table and a `LEFT JOIN`.

The holiday `Confraternização mundial` had no orders. It still appeared in the result because `LEFT JOIN` keeps all holidays, even when no matching orders exist.

### 6. Exercise 3.b — Top 3 Categories by Revenue

Calculated item revenue by product category for the complete months of 2018, including only rows where `counts_in_gmv` is true.

The top three categories were:

- `health_beauty`: 649,527.10
- `watches_gifts`: 636,028.89
- `sports_leisure`: 478,992.02

## Part 4 — History: When a Customer Moves

### 1. Inspecting Customer Orders Over Time

Inspected the orders of one customer and found that the customer used two different addresses over time. The first order was associated with Rio de Janeiro (RJ) in 2017, while the second was associated with São Paulo (SP) in 2018.

This showed why customer address history can matter when analyzing past sales.

### 2. Checking the Current Customer Dimension

Checked the customer's record in `mart.dim_customer`. The table contained only the newest address, São Paulo (SP), because the dimension keeps one current record per customer.

This means that the customer's previous address in Rio de Janeiro is not available in this table.

### 3. Understanding Type 1 and Type 2 History

Learned the difference between two approaches to handling changes in dimension data:

- **Type 1:** Replaces old information with the newest values and does not preserve history.
- **Type 2:** Keeps multiple records to preserve changes over time.

Type 2 uses `valid_from` and `valid_to` to identify when each version of a customer's information is valid.

### 4. Building the Customer History Dimension

Created `mart.dim_customer_history` to preserve each customer's address history.

Used `LEAD()` with `PARTITION BY` and `ORDER BY` to identify when each address version started and when the next version began. Added `customer_id` as the primary key and inspected the customer's address history.

### 5. Comparing Type 1 and Type 2 Customer Dimensions

Compared 2017 item revenue using the historical customer state from Type 2 and the current customer state from Type 1.

The total eligible revenue was R$ 6,108,492.27, while R$ 4,836.23 was associated with a different state when using the current address.

This demonstrated how keeping address history can improve historical sales reporting.

### 6. Exercise 4.a — Customers with Orders in Multiple States

Counted the customers who had orders associated with two or more different states using `mart.dim_customer_history`.

Grouped the records by `customer_unique_id` and used `COUNT(DISTINCT customer_state)` to identify customers with multiple states.

The result was **39 customers**.

## Part 5 — Personal Data

### 1. Inspecting Customer Personal Data

Inspected the customer's records and found that the same customer ID was associated with two different zip codes, cities, and states. This showed how customer identifiers and location details can reveal information about a person's identity and location.

### 2. Understanding Personal Data

Learned that personal data includes information that can identify a person directly or indirectly. Customer IDs, zip codes, cities, and review comments may reveal personal information, especially when combined. A state alone is generally too broad to identify an individual.

### 3. Understanding Data Protection Laws

Reviewed the main principles of the Brazilian LGPD and European GDPR. Both emphasize using personal data for a clear purpose, collecting only the necessary information, protecting it, and limiting access to authorized people.

### 4. Hashing a Zip Code

Used SHA-256 to convert a zip code into a hash. Created a dictionary containing the hashes of all possible five-digit zip codes to demonstrate that a hash can still be identified when the original values come from a small and predictable range.

### 5. Protecting Hashes with a Salt

Loaded the secret `HASH_SALT` from the `.env` file and created a `hide()` function that combines the salt with a value before hashing it. Tested the salted hash against the dictionary of ordinary zip code hashes and confirmed that it was not found.

### 6. Preparing Data for the Advertising Agency

Prepared separate order and customer datasets, generated a consistent hashed customer key using the same secret salt, and removed the original customer IDs. Merged both datasets using `person_key` with `many_to_one` validation.

The final dataset contained 99,441 rows and four columns: purchase date, payment value, person key, and customer state.

### 7. Understanding the Limits of Hashed Identifiers

Confirmed that the agency can analyze orders and customer activity without receiving the original customer IDs or address details. However, the hashed customer key remains pseudonymized data for the company because the company controls the secret salt. The salt must never be shared externally.

### 8. Creating a Read-Only Database Role

Created the `mart_reader` role if it did not already exist. Granted it permission to use the `mart` schema and read all existing tables inside it using `SELECT`. This applies the principle of limiting database access to the required permissions.

### 9. Testing Read Access to the Mart Schema

Created a `read_as_reader()` function that executes SQL using the `mart_reader` role. Successfully counted 99,441 orders in `mart.fact_orders`, confirming that the role can read the mart schema.

### 10. Verifying Restricted Database Access

Attempted to read `clean.customers` using the `mart_reader` role. PostgreSQL returned an `InsufficientPrivilege` error because the role does not have permission to access the `clean` schema. This confirmed that its access is limited to `mart`.

### 11. Applying the Least Privilege Principle

Confirmed that `mart_reader` can access the analytical tables but cannot read the underlying clean customer data. This demonstrates the least privilege principle, where each database user receives only the permissions required for their work.

### 12. Exercise 5.a — Testing Holiday Reader Permissions

Created the `holiday_reader` role with access to the `clean` schema and SELECT permission only on `clean.holidays`.

Successfully counted 39 records in `clean.holidays`. An attempt to read `clean.orders` returned an `InsufficientPrivilege` error, confirming that the role cannot access tables beyond its granted permissions.

## Errors and Lessons Learned

### 1. Duplicate Customer Primary Key

**What happened:** Adding a primary key to the initial `dim_customer` table failed because some customers appeared more than once with different cities or states.

**What I learned:** A dimension table must contain only one row for each key. I used `ROW_NUMBER()` to keep the newest customer record and create a unique customer dimension.

### 2. Insufficient Database Permissions

**What happened:** The `mart_reader` role could read tables in the `mart` schema but received an `InsufficientPrivilege` error when trying to access tables in the `clean` schema. The `holiday_reader` role also received an access error when trying to read `clean.orders`.

**What I learned:** Database roles restrict access according to their granted permissions. A role should receive only the access required for its task, following the principle of least privilege.
