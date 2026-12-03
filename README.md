# Olist Customer Retention Data Warehouse

## Project Overview

This project transforms the Brazilian Olist e-commerce dataset into a MySQL star-schema data warehouse for customer retention, purchasing behavior, and delivery performance analysis.

The goal is to build a repeatable data pipeline that loads raw CSV files, creates dimension and fact tables, and validates data quality automatically.

## Business Problem

E-commerce businesses need to understand customer purchasing behavior, repeat purchases, order activity, and delivery performance.

This warehouse provides a structured foundation for answering questions such as:

- How many unique customers place orders?
- What percentage of customers purchase only once?
- How many orders are delivered?
- What is the total payment value?
- How can customer and order activity be analyzed over time?

## Technology Stack

- Python
- MySQL 8.0
- SQL
- Pandas
- SQLAlchemy
- PyMySQL
- python-dotenv
- Git

## Data Warehouse Architecture

The project uses a star schema with four dimension tables and two fact tables.

### Schema Diagram

![Olist Warehouse ER Diagram](docs/er_diagram.png)

### Dimension Tables

| Table | Description |
|---|---|
| dim_customer | One row per unique customer |
| dim_product | Product and category information |
| dim_seller | Seller information |
| dim_date | Calendar attributes |

### Fact Tables

| Table | Grain |
|---|---|
| fact_orders | One row per order |
| fact_order_items | One row per order item |

Order-level payment, item, freight, and review metrics are aggregated before being joined to prevent double-counting.

## Project Structure

```text
olist-retention-warehouse/
│
├── data/
│   └── raw/
│
├── docs/
│   ├── er_diagram.png
│   └── reconciliation.md
│
├── sql/
│   ├── 01_schema.sql
│   ├── 02_load_dimensions.sql
│   ├── 03_load_facts.sql
│   └── 04_tests.sql
│
├── src/
│   ├── load_staging.py
│   ├── test_connection.py
│   ├── run_tests.py
│   └── run_all.py
│
├── .env
├── .gitignore
└── README.md
```

## Key Reconciliation Results

The warehouse successfully reproduced the key metrics from the original analysis.

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Unique customers | 96,096 |
| Delivered orders | 96,478 |
| Total payment value | R$16,008,872.12 |
| One-time buyers | 96.88% |

There were 93,099 one-time buyers.

## Data Quality Tests

Five automated checks validate the warehouse:

1. Duplicate order IDs
2. Orders without a matching customer
3. Negative item prices or freight values
4. Delivery dates before purchase dates
5. Fact and staging order count mismatch

All five tests passed during the fresh-database pipeline test.

## How to Run the Project

### 1. Prerequisites

Install:

- Python 3
- MySQL Server 8.0
- Git

### 2. Clone the repository

```bash
git clone https://github.com/christophermanaligod94/olist-retention-warehouse.git
cd olist-retention-warehouse
```

### 3. Install dependencies

```bash
pip install pandas sqlalchemy pymysql python-dotenv
```

### 4. Prepare the raw data

Place the nine Olist CSV files inside:

```text
data/raw/
```

### 5. Create the database

In MySQL Workbench, run:

```sql
CREATE DATABASE olist_dw
CHARACTER SET utf8mb4;
```

### 6. Configure the connection

Create a `.env` file in the project root:

```text
DB_URL=mysql+pymysql://root:YOURPASSWORD@localhost:3306/olist_dw
```

Replace `YOURPASSWORD` with your local MySQL password.

Do not commit your `.env` file.

### 7. Run the complete pipeline

```bash
python src/run_all.py
```

The pipeline automatically:

1. Loads raw CSV files into staging tables.
2. Creates the warehouse schema.
3. Loads dimension tables.
4. Loads fact tables.
5. Runs automated data quality tests.

## Dataset

Source: Brazilian E-Commerce Public Dataset by Olist.

The dataset is provided under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License (CC BY-NC-SA 4.0).

## Project Status

Completed: staging ingestion, star schema design, dimension and fact loading, automated data quality testing, reconciliation, and fresh-database pipeline validation.