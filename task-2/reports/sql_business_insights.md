# Task 2: SQL Business Insights Report

**Database:** `task-2/data/superstore_analytics.db` (SQLite 3.54.0, 5 normalized tables + 4 views)  
**Source:** 10 SQL Business Questions (`task-2/sql/04_business_questions.sql`) executed via `SQLAlchemy` and `pandas.read_sql()`

---

## Executive Summary of the 10 Business Questions

### Q1. Top 5 Products by Total Sales
| Product ID | Product Name | Category | Units Sold | Total Sales (USD) | Total Profit (USD) |
|---|---|---|---:|---:|---:|
| `TEC-CO-10004722` | Canon imageCLASS 2200 Advanced Copier | Technology | 20 | 61,599.82 | 25,199.93 |
| `OFF-BI-10003527` | Fellowes PB500 Electric Punch Plastic Comb Binding Machine | Office Supplies | 31 | 27,453.38 | 7,753.04 |
| `TEC-MA-10002412` | Cisco TelePresence System EX90 Videoconferencing Unit | Technology | 6 | 22,638.48 | -1,811.08 |
| `FUR-CH-10002024` | HON 5400 Series Task Chairs for Big and Tall | Furniture | 39 | 21,870.58 | 0.00 |
| `OFF-BI-10001359` | GBC DocuBind TL300 Electric Binding System | Office Supplies | 37 | 19,823.48 | 2,233.51 |

### Q2. Monthly Sales & Profit Trend (MoM Growth)
- Computed across all **48 months** (`2015-01` to `2018-12`) via `v_monthly_sales` and `LAG()`.
- Strong Q4 seasonality appears consistently across years, while Q1 dips sharply (e.g., `2015-02` at `-68.25%` MoM followed by `2015-03` rebound of `+1,132.13%`).

### Q3. Customer Segmentation by Lifetime Spend
| Spend Tier | Customers | Tier Sales (USD) | Tier Profit (USD) | Avg Spend (USD) | Avg Orders |
|---|---:|---:|---:|---:|---:|
| Silver ($1K–$4.9K) | 509 | 1,292,628.08 | 134,922.17 | 2,539.54 | 6.63 |
| Gold ($5K–$9.9K) | 97 | 647,048.59 | 84,777.09 | 6,670.60 | 8.12 |
| Platinum ($10K+) | 20 | 264,909.67 | 55,536.01 | 13,245.48 | 7.90 |
| Bronze (<$1K) | 167 | 92,333.16 | 11,173.93 | 552.89 | 4.12 |

- **Platinum & Gold customers** (`117` customers, `14.8%` of customer base) generate **39.7%** of total sales (`USD 911,958.26`) and **49.0%** of total profit (`USD 140,313.10`).

### Q4. Top 3 Most Profitable Products per Category
- **Technology:** Top 3 are all `Copiers` (`Canon imageCLASS 2200` at `USD 25,199.93`, `Hewlett Packard LaserJet 3310` at `USD 6,983.88`, `Canon PC1060` at `USD 4,570.93`).
- **Office Supplies:** `Fellowes PB500` (`USD 7,753.04`), `Ibico EPK-21` (`USD 3,345.28`), `Honeywell Enviracaire HEPA Air Cleaner` (`USD 3,247.02`).
- **Furniture:** Top 3 are all `Chairs` (`Hon Deluxe Fabric Stacking Chairs` at `USD 1,927.44`, `Global Deluxe High-Back Manager's Chair` at `USD 1,558.59`, `Hon Pagoda Stacking Chairs` at `USD 1,540.70`).

### Q5. Loss-Making Sub-Categories (`HAVING SUM(profit) < 0`)
| Category | Sub-Category | Line Items | Avg Discount | Total Sales (USD) | Total Profit (USD) |
|---|---|---:|---:|---:|---:|
| Furniture | Tables | 319 | 26.13% | 206,965.53 | -17,725.48 |
| Furniture | Bookcases | 228 | 21.11% | 114,880.00 | -3,472.56 |
| Office Supplies | Supplies | 190 | 7.68% | 46,673.54 | -1,189.10 |

### Q6. Regional & Segment Performance
- Highest-margin combination: **East / Home Office** (`21.01%` margin, `USD 26,721.28` profit).
- Largest revenue & profit cell: **West / Consumer** (`USD 362,880.77` sales, `USD 57,450.60` profit, `15.83%` margin).
- Lowest-margin cell: **Central / Consumer** (`3.40%` margin despite `USD 252,031.43` in sales).

### Q7. Shipping Mode Speed & Profitability
| Ship Mode | Orders | Avg Shipping Days | Total Sales (USD) | Total Profit (USD) | Profit Margin |
|---|---:|---:|---:|---:|---:|
| Standard Class | 2,994 | 5.01 | 1,357,934.37 | 164,100.85 | 12.08% |
| Second Class | 964 | 3.24 | 459,193.57 | 57,446.64 | 12.51% |
| First Class | 787 | 2.18 | 351,428.42 | 48,969.84 | 13.93% |
| Same Day | 264 | 0.04 | 128,363.13 | 15,891.76 | 12.38% |

### Q8. Top 10 States by Sales
- **Top Profitable Leaders:** California (`USD 457,687.63` sales, `USD 76,381.39` profit, `16.69%`), New York (`USD 310,876.27` sales, `USD 74,038.55` profit, `23.82%`), Michigan (`32.07%` margin), Virginia (`26.33%` margin), Washington (`24.09%` margin).
- **High-Revenue Loss States:** Texas (`-USD 25,729.36`), Ohio (`-USD 16,959.32`), Pennsylvania (`-USD 15,559.96`), Illinois (`-USD 12,607.89`), Florida (`-USD 3,399.30`).

### Q9. Year-over-Year (YoY) Category Growth
- **Technology** rebounded from `-7.13%` (2016) to `+39.06%` (2017) and `+20.04%` (2018).
- **Office Supplies** rebounded from `-9.58%` (2016) to `+34.03%` (2017) and `+33.79%` (2018).
- **Furniture** grew steadily (`+8.67%`, `+16.65%`, `+8.29%`) but profit remained flat (`USD 3,018.39` in 2018).

### Q10. Discount Band Impact on Loss Rate
| Discount Band | Line Items | Avg Profit / Item | Total Profit (USD) | Loss-Making Items |
|---|---:|---:|---:|---:|
| 0% (No Discount) | 4,798 | USD 66.90 | 320,987.60 | 0.63% |
| 1–20% (Low) | 3,803 | USD 26.50 | 100,785.47 | 14.33% |
| 21–40% (Medium) | 459 | -USD 78.01 | -35,805.41 | 93.03% |
| >40% (High) | 933 | -USD 106.71 | -99,558.59 | 100.00% |

- Every single line item (`100.00%`) discounted above `40%` and `93.03%` of items in `21–40%` resulted in a net loss.

---

![SQL Business Insights Charts](sql_business_insights_charts.png)
