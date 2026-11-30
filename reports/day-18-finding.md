# Day 18 — Marketplace Metrics Finding

## The question

How much does Olist keep from its orders, and which orders leave almost nothing?

## The answer

The analysis estimates marketplace revenue using a 15% commission, then subtracts vouchers and estimated card fees to calculate contribution margin. The average contribution margin was R$ 13.94, but small orders with a GMV of R$ 25 or less generated an average margin of only R$ 0.83.

![Take rate](figures/day-18-take-rate.png)

![Margin](figures/day-18-margin.png)

## How sure I am

The results depend on assumed business values: a 15% commission rate and a 2.5% credit-card fee. The calculations also use the task's assumptions about voucher payments and do not represent every actual marketplace cost.

## What to do next

The business could investigate whether orders with a GMV of R$ 25 or less need a different fee structure. Any change should first be tested to measure its effect on customer behavior and order volume.
