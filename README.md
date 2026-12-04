# Data Analysis Internship (ApexPlanet)

**Author:** KUMARI ARPANA SINHA  
**GitHub:** [@kumariarpanasinha](https://github.com/kumariarpanasinha)  
**Repository:** [Data-Analysis-Internship-](https://github.com/kumariarpanasinha/Data-Analysis-Internship-)

A structured portfolio repository documenting end-to-end data analytics tasks completed during the **ApexPlanet Data Analysis Internship**—covering Python environment setup, data cleaning, SQLite database integration, exploratory data analysis (EDA), executive reporting, and interactive dashboarding.

---

## Tech Stack

- **Language:** Python 3.13
- **Data Manipulation:** `pandas`, `numpy`
- **Data Visualization:** `matplotlib`, `seaborn`, `plotly`
- **Database & SQL:** `sqlalchemy`, SQLite
- **Notebooks:** `jupyter`, `ipykernel`

---

## Internship Tasks

| Task | Title | Dataset | Key Deliverables | Status |
|---|---|---|---|---|
| [Task 1](task-1/README.md) | Foundational Setup & Exploratory Data Analysis (EDA) | Sample Superstore Sales (`9,993` cleaned rows) | Cleaning script, SQLite DB, executed EDA notebook, 4 visual charts, summary report, interactive Plotly dashboard | Completed |

---

## Repository Structure

```text
Data-Analysis-Internship-/
├── .gitignore
├── README.md
└── task-1/
    ├── data/
    │   ├── superstore_raw.csv        # Raw dataset (10,800 rows)
    │   ├── superstore_cleaned.csv    # Cleaned dataset (9,993 rows)
    │   └── superstore.db             # SQLite database (table: orders)
    ├── notebooks/
    │   └── 01_eda_superstore.ipynb   # Executed EDA notebook (charts + SQL checks)
    ├── scripts/
    │   ├── verify_env.py             # Environment & library verification script
    │   ├── data_cleaning.py          # Data cleaning & SQLite export pipeline
    │   └── generate_dashboard.py     # Interactive 4-panel Plotly dashboard builder
    ├── reports/
    │   ├── eda_summary_report.md     # Executive EDA summary report
    │   ├── category_performance.png
    │   ├── region_segment_profit.png
    │   ├── monthly_sales_trend.png
    │   └── discount_vs_profit.png
    ├── dashboards/
    │   └── sales_dashboard.html      # Interactive Plotly HTML dashboard
    ├── requirements.txt
    └── README.md
```

---

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/kumariarpanasinha/Data-Analysis-Internship-.git
cd Data-Analysis-Internship-
```

### 2. Set Up Virtual Environment & Dependencies

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r task-1/requirements.txt
```

### 3. Verify Environment

```bash
python task-1/scripts/verify_env.py
```

### 4. Run Task 1 Pipeline

```bash
python task-1/scripts/data_cleaning.py
python task-1/scripts/generate_dashboard.py
jupyter notebook task-1/notebooks/01_eda_superstore.ipynb
```

---

## Task 1 Highlights (Sample Superstore Sales)

- **Date Range:** `2015-01-03` to `2018-12-30` (`5,009` unique orders across `793` customers)
- **Total Sales:** USD 2,296,919.49 | **Total Profit:** USD 286,409.08 (**12.47%** overall profit margin)
- **Top Performing Category:** `Technology` (USD 836,154.03 sales, USD 145,454.95 profit)
- **Key Risk Area:** Discounts above **20%** consistently erode margins, generating `-USD 135,364.00` in combined profit across `1,392` line items.

See [task-1/README.md](task-1/README.md) and [task-1/reports/eda_summary_report.md](task-1/reports/eda_summary_report.md) for the full breakdown and visualizations.
