# Day 21 — Finding

## The question

How can every analyst get the same numbers, with customer data kept safe?

## The answer

A star schema provides shared fact and dimension tables with clear grains and consistent business rules, helping analysts produce consistent results. Customer identifiers can be pseudonymized, and database roles can limit access to sensitive data.

[Star schema](../docs/star-schema.md)

## How sure I am

The tables were built and checked against the source data, and the notebook exercises confirmed the expected results. Access tests also confirmed that database roles can read only the tables they are permitted to access.

## What to do next

Use the shared mart tables for future analysis and keep access limited according to each user's responsibilities. Review the data model as new analytical requirements arise.
