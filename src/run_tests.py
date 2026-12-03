
import os
import sys

from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()

engine = create_engine(os.environ["DB_URL"])

tests = {
    "Duplicate order IDs": """
        SELECT order_id, COUNT(*) AS occurrences
        FROM fact_orders
        GROUP BY order_id
        HAVING COUNT(*) > 1
    """,

    "Orders without a matching customer": """
        SELECT fo.order_id, fo.customer_key
        FROM fact_orders fo
        LEFT JOIN dim_customer dc
            ON fo.customer_key = dc.customer_key
        WHERE dc.customer_key IS NULL
    """,

    "Negative prices or freight": """
        SELECT order_id, order_item_id, price, freight_value
        FROM fact_order_items
        WHERE price < 0 OR freight_value < 0
    """,

    "Delivery before purchase": """
        SELECT order_id, purchased_at, delivered_at
        FROM fact_orders
        WHERE delivered_at < purchased_at
    """,

    "Fact and staging row counts differ": """
        SELECT
            (SELECT COUNT(*) FROM fact_orders) AS fact_count,
            (SELECT COUNT(*) FROM stg_orders) AS staging_count
        WHERE
            (SELECT COUNT(*) FROM fact_orders)
            <>
            (SELECT COUNT(*) FROM stg_orders)
    """
}

failed_tests = 0

with engine.connect() as connection:
    for test_name, query in tests.items():
        result = connection.execute(text(query))
        rows = result.fetchall()

        if rows:
            print(f"FAIL: {test_name}")
            for row in rows:
                print("  ", row)
            failed_tests += 1
        else:
            print(f"PASS: {test_name}")

if failed_tests:
    print(f"\n{failed_tests} test(s) failed.")
    sys.exit(1)

print("\nAll data quality tests passed!")
