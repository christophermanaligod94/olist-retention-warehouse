# Warehouse Reconciliation

## Objective
Verify that the Olist retention warehouse reproduces the key metrics from the original customer and delivery analysis.

## Results

| Metric | Expected | Actual | Status |
|---|---:|---:|---|
| Total orders | 99,441 | 99,441 | Pass |
| Unique customers | 96,096 | 96,096 | Pass |
| Delivered orders | 96,478 | 96,478 | Pass |
| Total payment value | R$16.01M | R$16,008,872.12 | Pass |
| One-time buyers | 96.88% | 96.88% | Pass |

## Conclusion

All five reconciliation checks matched the original analysis.

The warehouse successfully reproduces the key order, customer, delivery, payment, and repeat-purchase metrics.

One-time buyers: 93,099 customers (96.88% of unique customers).
