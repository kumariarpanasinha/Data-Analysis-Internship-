# Data Analysis Internship (ApexPlanet)

**Author:** KUMARI ARPANA SINHA  
**GitHub:** [@kumariarpanasinha](https://github.com/kumariarpanasinha)  
**Repository:** [Data-Analysis-Internship-](https://github.com/kumariarpanasinha/Data-Analysis-Internship-)

A structured portfolio repository documenting end-to-end data analytics tasks completed during the **ApexPlanet Data Analysis Internship**—covering Python environment setup, data cleaning, relational SQLite database design, SQL querying, Python-SQL integration, exploratory data analysis (EDA), executive reporting, and interactive dashboarding.

---

## Tech Stack

- **Language:** Python 3.13
- **Data Manipulation:** `pandas`, `numpy`
- **Databases & SQL:** SQLite 3, `SQLAlchemy` (3NF tables, views, CTEs, window functions)
- **Data Visualization:** `matplotlib`, `seaborn`, `plotly`
- **Notebooks:** `jupyter`, `ipykernel`

---

## Internship Tasks

| Task | Title | Focus & Dataset | Key Deliverables | Status |
|---|---|---|---|---|
| [Task 1](task-1/README.md) | Foundational Setup & Exploratory Data Analysis (EDA) | Sample Superstore Sales (`9,993` cleaned rows) | Cleaning pipeline, SQLite DB, executed EDA notebook, 4 visual charts, summary report, interactive Plotly dashboard | Completed |
| [Task 2](task-2/README.md) | SQL for Data Extraction | Normalized 5-table SQLite DB + 4 Views | SQL scripts (fundamentals, advanced, 10 business questions), reusable `db_utils.py`, executed Python-SQL notebook, insights report & charts | Completed |

---

## Repository Structure

```text
Data-Analysis-Internship-/
├── .gitignore
├── README.md
├── task-1/
│   ├── data/
│   │   ├── superstore_raw.csv        # Raw dataset (10,800 rows)
│   │   ├── superstore_cleaned.csv    # Cleaned dataset (9,993 rows)
│   │   └── superstore.db             # SQLite database (table: orders)
│   ├── notebooks/
│   │   └── 01_eda_superstore.ipynb   # Executed EDA notebook
│   ├── scripts/
│   │   ├── verify_env.py             # Environment verification script
│   │   ├── data_cleaning.py          # Data cleaning & SQLite export pipeline
│   │   └── generate_dashboard.py     # Interactive 4-panel Plotly dashboard builder
│   ├── reports/
│   │   ├── eda_summary_report.md     # Executive EDA summary report
│   │   └── *.png                     # 4 exported EDA visual charts
│   ├── dashboards/
│   │   └── sales_dashboard.html      # Interactive Plotly HTML dashboard
│   ├── requirements.txt
│   └── README.md
└── task-2/
    ├── data/
    │   └── superstore_analytics.db   # 3NF SQLite DB (5 tables + 4 views)
    ├── sql/
    │   ├── 01_schema_and_views.sql   # Relational schema & reusable views
    │   ├── 02_sql_fundamentals.sql   # SELECT, WHERE, GROUP BY, HAVING, JOINs
    │   ├── 03_advanced_sql.sql       # Subqueries, CTEs, Window functions, Views
    │   └── 04_business_questions.sql # 10 business questions answered with SQL
    ├── scripts/
    │   ├── db_utils.py               # Reusable SQLAlchemy database utility module
    │   └── setup_database.py         # Builds & populates normalized SQLite DB
    ├── notebooks/
    │   └── 02_python_sql_integration.ipynb # Executed Python + SQLite notebook
    ├── reports/
    │   ├── sql_business_insights.md  # Findings from all 10 SQL business questions
    │   └── sql_business_insights_charts.png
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
python task-1/scripts/verify_env.py
```

### 3. Run Task 1 (Cleaning, EDA & Dashboard)

```bash
python task-1/scripts/data_cleaning.py
python task-1/scripts/generate_dashboard.py
jupyter notebook task-1/notebooks/01_eda_superstore.ipynb
```

### 4. Run Task 2 (Normalized SQLite DB & Python-SQL Integration)

```bash
python task-2/scripts/setup_database.py
jupyter notebook task-2/notebooks/02_python_sql_integration.ipynb
```

---

## Highlights Across Tasks

- **Superstore Sales Overview:** `USD 2,296,919.49` total sales, `USD 286,409.08` total profit (`12.47%` margin) across `5,009` orders and `793` customers (`2015–2018`).
- **Task 1 Insights:** Technology leads profit (`USD 145,454.95`), while `Tables` (`-USD 17,725.48`) and `Bookcases` (`-USD 3,472.56`) drag down Furniture margins.
- **Task 2 SQL Insights:** Top `117` Platinum & Gold customers drive `49.0%` of total profit, while `100.00%` of items discounted `>40%` lose money (`-USD 99,558.59`).
