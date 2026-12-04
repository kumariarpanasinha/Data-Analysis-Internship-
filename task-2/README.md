# Task 2: SQL for Data Extraction & Python Integration

**Author:** KUMARI ARPANA SINHA ([@kumariarpanasinha](https://github.com/kumariarpanasinha))  
**Organization:** ApexPlanet  
**Timeline:** 7 Days (Day 7–13)  
**Database:** SQLite 3 (`task-2/data/superstore_analytics.db`) + `SQLAlchemy`

---

## Objective

Master SQL querying for structured data extraction and business analysis—progressing from SQL fundamentals (`SELECT`, `GROUP BY`, `HAVING`, `JOINs`) to advanced SQL (`subqueries`, `CTEs`, window functions, and `views`), and integrating SQLite seamlessly with Python (`SQLAlchemy` + `pandas.read_sql()`) to answer 10 core business questions.

---

## Folder Structure

```text
task-2/
├── data/
│   └── superstore_analytics.db         # Normalized 3NF SQLite database (5 tables + 4 views)
├── sql/
│   ├── 01_schema_and_views.sql         # DDL for normalized tables, indexes, and 4 reusable views
│   ├── 02_sql_fundamentals.sql         # SELECT, WHERE, ORDER BY, LIMIT, GROUP BY, HAVING, JOINs
│   ├── 03_advanced_sql.sql             # Subqueries, CTEs (WITH), Window functions, Views
│   └── 04_business_questions.sql       # 10 business questions & analytical SQL queries
├── scripts/
│   ├── db_utils.py                     # Reusable SQLAlchemy database utility module
│   └── setup_database.py               # Imports Task 1 cleaned CSV into normalized SQLite DB
├── notebooks/
│   └── 02_python_sql_integration.ipynb # Executed notebook connecting Python + SQLite via SQLAlchemy
├── reports/
│   ├── sql_business_insights.md        # Full write-up of all 10 SQL business questions & findings
│   └── sql_business_insights_charts.png# 4-panel chart generated from SQL query outputs
└── README.md
```

---

## Database Schema (3NF Normalized Design)

The cleaned Superstore dataset (`9,993` rows from `task-1/data/superstore_cleaned.csv`) is normalized into **5 relational tables** and **4 reusable SQL views**:

| Object | Type | Rows | Key Columns |
|---|---|---:|---|
| `customers` | Table | 793 | `customer_id` (PK), `customer_name`, `segment` |
| `locations` | Table | 632 | `location_id` (PK), `postal_code`, `city`, `state`, `region`, `country` |
| `products` | Table | 1,894 | `product_key` (PK), `product_id`, `product_name`, `category`, `sub_category` |
| `orders` | Table | 5,009 | `order_id` (PK), `order_date`, `ship_date`, `ship_mode`, `customer_id` (FK), `location_id` (FK) |
| `order_items` | Table | 9,993 | `row_id` (PK), `order_id` (FK), `product_key` (FK), `sales`, `quantity`, `discount`, `profit` |
| `v_order_details` | View | 9,993 | Denormalized 5-table join for ad-hoc exploration |
| `v_monthly_sales` | View | 48 | Monthly orders, units, sales, profit, and profit margin |
| `v_customer_summary` | View | 793 | Customer lifetime spend, orders, profit, and order dates |
| `v_product_performance` | View | 1,894 | Product-level units, sales, profit, and margin |

---

## Activities Covered

### 1. Day 7–8: SQL Fundamentals ([sql/02_sql_fundamentals.sql](sql/02_sql_fundamentals.sql))
- Filtering & sorting (`SELECT`, `WHERE`, `ORDER BY`, `LIMIT`)
- Aggregations & post-aggregation filtering (`GROUP BY`, `HAVING`)
- Multi-table `INNER JOIN` and `LEFT JOIN` across `orders`, `order_items`, `customers`, `products`, and `locations`

### 2. Day 9–10: Advanced SQL ([sql/03_advanced_sql.sql](sql/03_advanced_sql.sql))
- **Subqueries:** Identifying orders exceeding the overall average order value
- **CTEs (`WITH`):** Computing regional share of total revenue and profit
- **Window Functions:** `ROW_NUMBER()`, `RANK()`, `LAG()`, `LEAD()`, and running cumulative totals (`SUM(...) OVER (...)`)
- **Reusable Views:** `v_order_details`, `v_monthly_sales`, `v_customer_summary`, `v_product_performance`

### 3. Day 11–13: Python + SQL Integration & 10 Business Questions
- Reusable database utility module: [scripts/db_utils.py](scripts/db_utils.py) (`get_engine`, `run_query`, `run_sql_file`, `execute_script`, `list_tables_and_views`, `get_table_counts`)
- Executed Jupyter Notebook: [notebooks/02_python_sql_integration.ipynb](notebooks/02_python_sql_integration.ipynb)
- 10 Business Questions ([sql/04_business_questions.sql](sql/04_business_questions.sql)):
  1. Top 5 products by total sales
  2. Monthly sales & profit trend with Month-over-Month (`MoM`) growth %
  3. Customer segmentation by lifetime spend (`Platinum`, `Gold`, `Silver`, `Bronze`)
  4. Top 3 most profitable products within each category
  5. Loss-making sub-categories and average discounts
  6. Region × Segment sales & margin matrix
  7. Shipping mode delivery speed & profitability
  8. Top 10 states by sales and profit margin
  9. Year-over-Year (`YoY`) category growth
  10. Discount band impact on profit and loss rate

---

## How to Run

From the repository root (with `.venv` activated):

```bash
# 1. Build & populate the normalized SQLite database + views
python task-2/scripts/setup_database.py

# 2. Launch the Python + SQL integration notebook
jupyter notebook task-2/notebooks/02_python_sql_integration.ipynb
```

Or run any SQL file directly with `sqlite3`:

```bash
sqlite3 -header -column task-2/data/superstore_analytics.db < task-2/sql/04_business_questions.sql
```

---

## Key Insights Visualized

![SQL Business Insights Charts](reports/sql_business_insights_charts.png)

- **Top Revenue Product:** `Canon imageCLASS 2200 Advanced Copier` (`USD 61,599.82` sales, `USD 25,199.93` profit).
- **High-Value Customer Concentration:** `Platinum` + `Gold` customers (`117` out of `793`) drive `49.0%` of total profit.
- **Discount Loss Cliff:** `93.03%` of items discounted `21–40%` and `100.00%` of items discounted `>40%` are unprofitable.
- Full SQL results & findings are available in [reports/sql_business_insights.md](reports/sql_business_insights.md).

---

## LinkedIn Post Draft

> Task 2 done! Mastered SQL queries for business insights. Integrated Python with SQLite for automated data extraction. #SQL #DataAnalytics
