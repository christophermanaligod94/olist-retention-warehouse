

# Olist Customer Retention Data Warehouse & Repeat-Purchase Prediction

## Project Overview

This project builds a MySQL data warehouse using the Brazilian Olist E-Commerce Public Dataset and extends it with an initial machine learning experiment to explore customer repeat-purchase behavior.

The project is organized into two phases:

- **Week 1 – Data Warehouse:** Build a repeatable data pipeline, transform raw CSV files into a dimensional model, and validate data quality.
- **Week 2 – Customer Retention Prediction:** Create a customer-level dataset to investigate whether a customer makes another purchase within 180 days of their first eligible order, then train baseline classification models.

The goal is to demonstrate practical skills in SQL, Python, data modeling, ETL automation, data quality testing, and introductory machine learning.

## Business Problem

E-commerce businesses need to understand customer purchasing behavior, repeat purchases, order activity, and delivery performance.

This project provides a foundation for answering questions such as:

- How many unique customers place orders?
- What percentage of customers purchase only once?
- How many orders are successfully delivered?
- What is the total payment value?
- How does delivery performance vary over time?
- Can customer repeat-purchase behavior be predicted using available order information?

## Technology Stack

- Python
- MySQL 8.0
- SQL
- Pandas
- SQLAlchemy
- PyMySQL
- python-dotenv
- scikit-learn
- Git and GitHub

## Data Warehouse Architecture

The warehouse uses a star-schema design with four dimension tables and two fact tables.

### Schema Diagram

![Olist Warehouse ER Diagram](docs/er_diagram.png)

### Dimension Tables

| Table | Description |
|---|---|
| `dim_customer` | Customer information, using the unique customer identifier |
| `dim_product` | Product and category information |
| `dim_seller` | Seller information |
| `dim_date` | Calendar attributes |

### Fact Tables

| Table | Grain |
|---|---|
| `fact_orders` | One row per order |
| `fact_order_items` | One row per order item |

Order-level payment, item, freight, and review metrics are aggregated before being joined to prevent double-counting caused by one-to-many joins.

### Important Design Decisions

- `customer_unique_id` is used to identify individual customers across multiple orders.
- `fact_orders` maintains one row per order.
- `fact_order_items` maintains one row per order item.
- Item, payment, and review information is aggregated separately before joining to the order-level fact table.
- Automated tests validate key relationships and data consistency.

## Project Structure

```text
olist-retention-warehouse/
│
├── data/
│   └── raw/                  # Original Olist CSV files (not committed)
│
├── docs/
│   ├── er_diagram.png
│   └── reconciliation.md
│
├── sql/
│   ├── 01_schema.sql
│   ├── 02_load_dimensions.sql
│   ├── 03_load_facts.sql
│   ├── 04_tests.sql
│   └── 05_first_orders.sql
│
├── src/
│   ├── load_staging.py
│   ├── test_connection.py
│   ├── run_tests.py
│   ├── run_all.py
│   └── model.py
│
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

The `.env` file contains local database credentials and should never be committed to GitHub.

## Key Reconciliation Results

The completed warehouse contains the following results:

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Unique customers | 96,096 |
| Delivered orders | 96,478 |
| Total payment value | R$16,008,872.12 |
| One-time buyers | 96.88% |

There were 93,099 one-time buyers.

These results provide a baseline view of customer purchasing behavior and order activity.

## Data Quality Tests

Five automated checks validate the warehouse:

1. Duplicate order IDs.
2. Orders without a matching customer.
3. Negative item prices or freight values.
4. Delivery dates before purchase dates.
5. Fact and staging order count mismatch.

All five tests passed during the fresh-database pipeline test.

## Week 2 – Repeat-Purchase Prediction

### Objective

The second phase explores whether customer order information can help identify customers who are more likely to make another purchase.

The target variable is:

`repeat_180d`

- `1` = Customer makes another qualifying purchase within 180 days.
- `0` = No qualifying repeat purchase within 180 days.

The dataset excludes first-order records that do not have a complete 180-day observation window.

**Important:** The current SQL selects the first delivered and reviewed order for each customer. This is the current experimental population definition and still needs validation against the intended definition of a customer's first order overall.

### Features

The initial model uses the following features:

| Feature | Description |
|---|---|
| `items_total` | Total item value |
| `freight_total` | Total freight value |
| `payment_total` | Total payment value |
| `delay_days` | Delivery delay in days |
| `is_late` | Whether the order was delivered late |
| `review_score` | Customer review score |

The prediction point is intended to be after the first order has been delivered and reviewed, so delivery and review information can be available to the model.

### Models

Two baseline classification models were tested:

- Logistic Regression
- Histogram-Based Gradient Boosting Classifier

### Initial Model Results

| Metric | Logistic Regression | Gradient Boosting |
|---|---:|---:|
| ROC-AUC | 0.499 | 0.514 |
| PR-AUC | 0.026 | 0.026 |
| Repeat buyers captured in top 20% | 20.7% | 21.5% |

Test-set repeat-purchase rate: **2.45%**

### Initial Interpretation

The initial models show weak predictive performance.

Gradient Boosting performed slightly better than Logistic Regression, but both models are close to random classification performance.

The results suggest that the current features provide limited information for identifying repeat buyers.

These results are preliminary. The customer population definition, outcome-window boundaries, and time-based validation design still need further review before the metrics can be treated as final.

## How to Run the Project

### 1. Prerequisites

Install:

- Python 3
- MySQL Server 8.0
- Git

### 2. Clone the Repository

```bash
git clone https://github.com/christophermanaligod94/olist-retention-warehouse.git
cd olist-retention-warehouse
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

### 4. Prepare the Raw Data

Download the Brazilian Olist E-Commerce Public Dataset and place the nine CSV files inside:

```text
data/raw/
```

### 5. Create the Database

In MySQL Workbench, run:

```sql
CREATE DATABASE olist_dw
CHARACTER SET utf8mb4;
```

### 6. Configure the Database Connection

Create a `.env` file in the project root:

```text
DB_URL=mysql+pymysql://root:YOURPASSWORD@localhost:3306/olist_dw
```

Replace `YOURPASSWORD` with your local MySQL password.

Do not commit your `.env` file or share your database credentials.

### 7. Run the Complete Warehouse Pipeline

```bash
python src/run_all.py
```

The pipeline automatically:

1. Loads raw CSV files into staging tables.
2. Creates the warehouse schema.
3. Loads dimension tables.
4. Loads fact tables.
5. Runs automated data quality tests.

### 8. Run the Repeat-Purchase Model

After the warehouse has been built and the Week 2 SQL dataset is available, run:

```bash
python src/model.py
```

The script trains the baseline models and displays their evaluation metrics.

