
# Week 2: Repeat-Purchase Analysis

## Objective

Prepare a customer-level dataset for predicting whether a customer will make another purchase within 180 days.

## Dataset

Source: Olist Brazilian E-commerce Data Warehouse

SQL script: `sql/05_first_orders.sql`

Eligible customer records: **66,183**

Each record represents one customer's first eligible delivered and reviewed order.

## Target Variable

`repeat_180d`

- `1` = Customer made another qualifying purchase within 180 days.
- `0` = No qualifying repeat purchase was recorded within 180 days.

## Initial Results

| Repeat Purchase | Customer Count |
|---|---:|
| No (0) | 64,399 |
| Yes (1) | 1,784 |
| Total | 66,183 |

## Initial Finding

The observed repeat-purchase rate is approximately **2.70%**.

This indicates a highly imbalanced target variable, which will need to be considered during model development and evaluation.

## Next Steps

1. Validate the first-order definition and 180-day observation window.
2. Review potential data leakage.
3. Prepare customer-level model features.
4. Split the data using a time-based approach.
5. Train and evaluate a repeat-purchase prediction model.
