# Day 18 — Metrics That Run a Marketplace

## Part 0 — One Order, from the Customer to Olist

### Main Order

The customer paid R$ 140.06 for the order. However, this amount does not all belong to Olist.

Based on the assumptions in the task, the payment is divided as follows:

| Who              |  Gets (R$) |
| ---------------- | ---------: |
| The seller       |      93.33 |
| The carrier      |      30.26 |
| The card company |       3.50 |
| Olist            |      12.97 |
| **Total**        | **140.06** |

Olist keeps R$ 12.97, which is approximately 9% of the customer's total payment.

### Exercise 0.a

The second order contains one item priced at R$ 9.90 and freight of R$ 15.10. The customer paid R$ 25.00 by credit card.

Based on the task assumptions, the approximate distribution is:

| Who              | Gets (R$) |
| ---------------- | --------: |
| The seller       |      8.41 |
| The carrier      |     15.10 |
| The card company |      0.62 |
| Olist            |      0.86 |

Olist keeps approximately 3.44% of the customer's payment. The displayed amounts may differ from the original total by one cent because each amount is rounded separately.

### Business Answer

No, Olist did not make R$ 140.06. The payment is distributed among the seller, the carrier, and the card company, while Olist keeps only R$ 12.97 after the card fee, based on the assumptions used in this example.

## Part 1 — GMV: Which Orders Count?

### Monthly GMV

I calculated the monthly Gross Merchandise Value (GMV) from January to August 2018 using three different definitions:

- `all_orders`: Includes all orders, regardless of status.
- `not_canceled`: Excludes canceled and unavailable orders.
- `delivered`: Includes only delivered orders.

The query joined the orders and order items tables, summed item prices, and grouped the results by month. Freight was excluded because GMV in this task represents item sales only.

### Monthly Results

| Month   | all_orders | not_canceled |  delivered |
| ------- | ---------: | -----------: | ---------: |
| 2018-01 | 950,030.36 |   945,456.29 | 924,645.00 |
| 2018-02 | 844,178.71 |   837,895.43 | 826,437.13 |
| 2018-03 | 983,213.44 |   981,051.06 | 953,356.25 |
| 2018-04 | 996,647.75 |   993,592.98 | 973,534.09 |
| 2018-05 | 996,517.68 |   992,871.75 | 977,544.69 |
| 2018-06 | 865,124.31 |   863,265.53 | 856,077.86 |
| 2018-07 | 895,507.22 |   878,044.27 | 867,953.46 |
| 2018-08 | 854,686.33 |   848,860.10 | 838,576.64 |

### Month with the Highest GMV

Using `idxmax()`, I identified the month with the highest GMV in each category:

- All orders: April 2018.
- Non-canceled orders: April 2018.
- Delivered orders: May 2018.

The result changes depending on which order statuses are included. This shows why a metric must have a clear definition before comparing results.

### Exercise 1.a — Seller Concentration

I calculated the total GMV for each seller from January to August 2018, excluding canceled and unavailable orders.

I then selected the top 10% of sellers based on their GMV and calculated their share of total GMV.

**Result:**

The top 10% of sellers generated **63.58%** of total GMV.

Compared with Day 3, where the same group generated 67.6% of item sales, this represents a decrease of 4.02 percentage points.

### Business Answer

Olist still shows significant seller concentration. A relatively small group of sellers generates a large share of the marketplace's GMV, with the top 10% contributing 63.58%.

This suggests that the marketplace depends considerably on a relatively small group of high-performing sellers.

## Part 2 — Net Revenue and the Take Rate

### Understanding Net Revenue

Net revenue is the money Olist keeps after subtracting vouchers from its commission.

The commission is assumed to be 15% of GMV. Card fees are not deducted here because they are operating costs and will be included in Part 3.

The take rate is calculated as:

`Take Rate = Net Revenue / GMV * 100`

### Example Order

I examined an order paid using both a credit card and a voucher.

- Credit card payment: R$ 20.94
- Voucher payment: R$ 97.50
- Total item prices: R$ 88.99
- Total freight: R$ 29.45

Using the assumption that Olist pays for all vouchers:

- Commission: R$ 13.35
- Voucher cost: R$ 97.50
- Net revenue: R$ -84.15

The order had negative net revenue because the voucher amount was greater than the commission.

### Monthly Results

I calculated monthly GMV, voucher amounts, net revenue, and take rate from January to August 2018. Canceled and unavailable orders were excluded.

| Month   |        GMV |  Vouchers | Net Revenue | Take Rate |
| ------- | ---------: | --------: | ----------: | --------: |
| 2018-01 | 945,456.29 | 29,579.72 |  112,238.72 |    11.87% |
| 2018-02 | 837,895.43 | 21,712.67 |  103,971.64 |    12.41% |
| 2018-03 | 981,051.06 | 25,866.50 |  121,291.16 |    12.36% |
| 2018-04 | 993,592.98 | 21,779.10 |  127,259.85 |    12.81% |
| 2018-05 | 992,871.75 | 21,290.44 |  127,640.32 |    12.86% |
| 2018-06 | 863,265.53 | 23,349.04 |  106,140.79 |    12.30% |
| 2018-07 | 878,044.27 | 19,933.84 |  111,772.80 |    12.73% |
| 2018-08 | 848,860.10 | 17,337.65 |  109,991.37 |    12.96% |

### Why Was January's Take Rate the Lowest?

The commission remained at 15%, but vouchers reduced Olist's net revenue.

In January, vouchers represented approximately 3.13% of GMV, leaving a take rate of 11.87%.

In August, vouchers represented approximately 2.04% of GMV, leaving a higher take rate of 12.96%.

I also created a chart comparing the monthly take rate with the 15% commission rate.

![Take rate](figures/day-18-take-rate.png)

### Exercise 2.a — August Voucher Payments

I grouped August voucher payments by order status and checked whether the orders had items.

| Order Status | Total Vouchers | Voucher Orders | Orders with Items | Orders without Items |
| ------------ | -------------: | -------------: | ----------------: | -------------------: |
| canceled     |      17,631.55 |             52 |                 1 |                   51 |
| delivered    |      17,278.79 |            179 |               179 |                    0 |
| shipped      |          58.86 |              1 |                 1 |                    0 |
| **Total**    |  **34,969.20** |        **232** |           **181** |               **51** |

The total August voucher payments were R$ 34,969.20. However, R$ 17,631.55 belonged to canceled orders, which were excluded from the monthly calculation.

The remaining R$ 17,337.65 came from delivered and shipped orders, matching the August voucher amount in the monthly results.

Among the 52 canceled orders with vouchers, only one had items, while 51 had no matching items in the order items table.

### Business Answer

Olist's take rate increased from 11.87% in January to 12.96% in August, even though the commission remained at 15%.

The main reason was the decrease in voucher payments as a share of GMV. Since vouchers reduce net revenue, lower voucher amounts allowed Olist to keep a larger share of its sales.

## Part 3 — Contribution Margin

### Overall Contribution Margin

I calculated the contribution margin for 53,530 orders from January to August 2018. The calculation uses a 15% commission on GMV, subtracts voucher payments, and deducts a 2.5% card fee.

- Average contribution margin: R$ 13.94
- Median contribution margin: R$ 10.49
- Orders with negative margin: 3.4%

### Margin by Order Size

| GMV Range (R$) | Number of Orders | Average Margin (R$) |
| -------------- | ---------------: | ------------------: |
| (0, 25]        |            5,284 |                0.83 |
| (25, 50]       |           10,818 |                2.83 |
| (50, 100]      |           14,748 |                6.68 |
| (100, 200]     |           14,715 |               14.62 |
| (200, 500]     |            6,015 |               32.92 |
| (500, 10000]   |            1,950 |              102.33 |

The results show that higher-value orders generally leave a higher average contribution margin.

![Contribution Margin](figures/day-18-margin.png)

### Small Orders Analysis

Orders with a GMV of R$ 25 or less represent 9.9% of all orders but contribute only 0.6% of the total contribution margin.

| Metric               |  Result |
| -------------------- | ------: |
| Average commission   | R$ 2.75 |
| Average vouchers     | R$ 1.32 |
| Average card fee     | R$ 0.59 |
| Orders with vouchers |    4.7% |
| Median margin        | R$ 2.11 |

Although only 4.7% of small orders contain vouchers, their average voucher deduction is significant. This reduces the average contribution margin to less than R$ 1.

### Exercise 3.a — Customer-Funded Vouchers

After treating vouchers as customer-funded gift cards, I recalculated the contribution margin without subtracting voucher payments.

- Orders with negative margin: 5
- Share of all orders: approximately 0.01%

The remaining losses are mainly caused by card fees being higher than the commission earned on very small orders.

### Business Question

Orders with a GMV of R$ 25 or less leave Olist an average contribution margin of only R$ 0.83. Testing an additional fee could be considered, but the team should evaluate its effect on customer behavior and order volume before applying it.

## Part 4 — The Metric Tree

### Monthly Metrics

I calculated the monthly orders, items, GMV, AOV, items per order, and price per item from January to August 2018.

### July vs. August

| Metric          | Percentage Change |
| --------------- | ----------------: |
| Orders          |            +3.02% |
| Items           |            +2.51% |
| GMV             |            -3.32% |
| AOV             |            -6.15% |
| Items per Order |            -0.49% |
| Price per Item  |            -5.70% |

Although the number of orders increased in August, GMV decreased because the average order value fell. The main reason was that customers purchased lower-priced items.

### North-Star Metric

A useful North-Star Metric for Olist could be the number of successfully delivered orders. It focuses on completed customer purchases rather than sales value alone. However, it should be monitored with guardrail metrics such as late delivery share to make sure customer experience does not get worse.

### Exercise 4.a — January vs. May

| Metric          | Percentage Change |
| --------------- | ----------------: |
| Orders          |            -4.93% |
| Items           |            -3.36% |
| GMV             |            +5.02% |
| AOV             |           +10.46% |
| Items per Order |            +1.75% |
| Price per Item  |            +8.67% |

The number of orders decreased by 4.93% from January to May, but GMV increased by 5.02%. The main reason was the 10.46% increase in AOV, supported by a higher average price per item.

### Business Question

Both the sales team and the GMV report are correct. August had more orders than July, but customers purchased lower-priced items, which reduced the average order value and caused GMV to fall.

## Part 5 — CAC and LTV, Honestly

### Customer Acquisition Cost (CAC)

The marketplace spent R$ 30,000 on advertising and acquired 600 new customers.

CAC = R$ 30,000 / 600 = R$ 50 per customer.

### Customer Orders

I examined five customers and found:

- Average number of orders: 3
- Median number of orders: 1

The difference shows how one highly active customer can increase the average.

### LTV Calculation

| Method                               | LTV (R$) | LTV / CAC |
| ------------------------------------ | -------: | --------: |
| Margin, all customers, two years     |       42 |      0.84 |
| Price of the goods instead of margin |      420 |       8.4 |
| Only the best customer               |      140 |       2.8 |
| Ten years instead of two             |      210 |       4.2 |

Three assumptions can make LTV look too high:

1. Using GMV instead of margin counts the full product value, even though most of the money goes to sellers.
2. Using only the best customer ignores the behavior of the other customers.
3. Assuming ten years instead of two increases the estimated value without evidence that customers will remain active that long.

The more realistic LTV is R$ 42, compared with a CAC of R$ 50.

### Exercise 5.a — Changing Noah's Orders

After changing Noah's orders from 10 to 2:

- Average number of orders: 1.4
- Median number of orders: 1
- Honest LTV: R$ 19.60

This shows how one highly active customer can significantly increase the average.

### Business Question

Before increasing the advertising budget, the team should verify that LTV is calculated using contribution margin, all customers, and a fixed time period. Under the given assumptions, the honest LTV is R$ 42, which is lower than the CAC of R$ 50. Therefore, increasing the advertising budget without further investigation would be risky.
