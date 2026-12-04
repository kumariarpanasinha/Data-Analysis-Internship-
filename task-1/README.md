# Task 1: Foundational Setup & Exploratory Data Analysis (EDA)

**Author:** KUMARI ARPANA SINHA ([@kumariarpanasinha](https://github.com/kumariarpanasinha))  
**Timeline:** 6 Days  
**Dataset:** Sample Superstore Sales (`2015-01-03` to `2018-12-30`)  

---

## Objective

Set up a reproducible Python data analytics environment, build a clean project repository structure, ingest and clean a real-world sales dataset into CSV and SQLite formats, and perform exploratory data analysis (EDA) with static and interactive visualizations.

---

## Folder Structure

```text
task-1/
├── data/
│   ├── superstore_raw.csv        # Raw Superstore Sales CSV (10,800 rows)
│   ├── superstore_cleaned.csv    # Cleaned & feature-engineered CSV (9,993 rows)
│   └── superstore.db             # SQLite database containing table 'orders'
├── notebooks/
│   └── 01_eda_superstore.ipynb   # Executed Jupyter Notebook (EDA + SQLAlchemy queries)
├── scripts/
│   ├── verify_env.py             # Checks Python version & required packages
│   ├── data_cleaning.py          # Cleans raw CSV, engineers features, exports CSV + SQLite
│   └── generate_dashboard.py     # Generates interactive Plotly HTML dashboard
├── reports/
│   ├── eda_summary_report.md     # Detailed executive summary of findings
│   ├── category_performance.png  # Category sales/profit & sub-category profit chart
│   ├── region_segment_profit.png # Regional sales & segment profit heatmap
│   ├── monthly_sales_trend.png   # Monthly revenue & profit time-series
│   └── discount_vs_profit.png    # Discount vs. profit scatter & discount band chart
├── dashboards/
│   └── sales_dashboard.html      # Interactive 4-panel Plotly dashboard
├── requirements.txt
└── README.md
```

---

## Environment Setup

From the repository root:

1. **Create and activate a virtual environment (Python 3.13):**
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   ```
2. **Install required libraries** (`pandas`, `numpy`, `matplotlib`, `seaborn`, `plotly`, `sqlalchemy`, `jupyter`, `ipykernel`):
   ```bash
   pip install -r task-1/requirements.txt
   ```
3. **Verify environment setup:**
   ```bash
   python task-1/scripts/verify_env.py
   ```

---

## Pipeline & Usage

1. **Run Data Cleaning & SQLite Export** ([scripts/data_cleaning.py](scripts/data_cleaning.py)):
   ```bash
   python task-1/scripts/data_cleaning.py
   ```
   What this script does:
   - Loads [data/superstore_raw.csv](data/superstore_raw.csv) (`10,800` rows, `21` columns).
   - Drops `806` appended non-order/metadata rows missing `Order Date`, `Ship Date`, `Sales`, or `Profit`.
   - Standardizes column names to `snake_case` and trims string whitespace.
   - Parses `order_date` and `ship_date` as `datetime` and casts numeric metrics.
   - Imputes `11` missing `postal_code` values (`Burlington, Vermont`) with `05401` and zero-pads ZIP codes to 5 digits.
   - Removes `1` duplicate line item (excluding `row_id`), resulting in **`9,993` clean order line items**.
   - Engineers analysis columns: `order_year`, `order_month`, `order_year_month`, `order_quarter`, `shipping_days`, `profit_margin`, and `is_profitable`.
   - Exports [data/superstore_cleaned.csv](data/superstore_cleaned.csv) and writes table `orders` to [data/superstore.db](data/superstore.db) via `SQLAlchemy`.

2. **Explore the Executed EDA Notebook** ([notebooks/01_eda_superstore.ipynb](notebooks/01_eda_superstore.ipynb)):
   ```bash
   jupyter notebook task-1/notebooks/01_eda_superstore.ipynb
   ```
   Covers data quality checks, KPI summary, category/sub-category breakdown, regional & segment heatmaps, monthly trends, discount impact analysis, and `SQLAlchemy` SQL queries against `data/superstore.db`.

3. **Generate & View the Interactive Dashboard** ([scripts/generate_dashboard.py](scripts/generate_dashboard.py)):
   ```bash
   python task-1/scripts/generate_dashboard.py
   ```
   Open [dashboards/sales_dashboard.html](dashboards/sales_dashboard.html) in any web browser to interact with the 4-panel Plotly dashboard.

---

## Key KPIs & Findings

| Metric | Value |
|---|---|
| Cleaned Line Items | `9,993` (from `10,800` raw rows) |
| Unique Orders | `5,009` |
| Unique Customers | `793` |
| Total Sales | `USD 2,296,919.49` |
| Total Profit | `USD 286,409.08` |
| Overall Profit Margin | `12.47%` |
| Average Shipping Time | `3.96 days` |

### Category Breakdown

| Category | Total Sales | Total Profit |
|---|---:|---:|
| Technology | USD 836,154.03 | USD 145,454.95 |
| Office Supplies | USD 719,047.03 | USD 122,490.80 |
| Furniture | USD 741,718.42 | USD 18,463.33 |

### Regional Breakdown

| Region | Total Sales | Total Profit |
|---|---:|---:|
| West | USD 725,457.82 | USD 108,418.45 |
| East | USD 678,499.87 | USD 91,534.84 |
| Central | USD 501,239.89 | USD 39,706.36 |
| South | USD 391,721.90 | USD 46,749.43 |

### Key Takeaways

- **Technology & Office Supplies drive profitability:** `Copiers` (`USD 55,617.82`), `Phones` (`USD 44,515.73`), and `Accessories` (`USD 41,936.64`) are the highest-profit sub-categories.
- **Furniture suffers from thin margins:** `Tables` (`-USD 17,725.48`) and `Bookcases` (`-USD 3,472.56`) are net loss-makers despite strong sales volume.
- **Heavy discounting erodes profit:** Orders with `0%` discount average `USD 66.90` profit (`USD 320,987.60` total), whereas discounts above `20%` (`21–40%` and `>40%`) average `-USD 78.01` and `-USD 106.71` per item respectively—wiping out `USD 135,364.00` in profit.

---

## Visual Reports

### Category & Sub-Category Performance
![Category & Sub-Category Performance](reports/category_performance.png)

### Regional Sales & Segment Profit Heatmap
![Regional Sales & Segment Profit](reports/region_segment_profit.png)

### Monthly Sales & Profit Trend
![Monthly Sales & Profit Trend](reports/monthly_sales_trend.png)

### Discount vs. Profit Impact
![Discount vs Profit](reports/discount_vs_profit.png)

---

For the complete written report, see [reports/eda_summary_report.md](reports/eda_summary_report.md).
