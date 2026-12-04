-- Task 2 (Day 9-10): Advanced SQL
-- Covers: Subqueries, CTEs (WITH), Window Functions (ROW_NUMBER, RANK, LAG, LEAD), and Views

-- 1. Subquery: Orders whose total value exceeds the average order value
SELECT
    o.order_id,
    o.order_date,
    c.customer_name,
    ROUND(SUM(oi.sales), 2) AS order_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, c.customer_name
HAVING SUM(oi.sales) > (
    SELECT AVG(order_sales)
    FROM (
        SELECT SUM(sales) AS order_sales
        FROM order_items
        GROUP BY order_id
    )
)
ORDER BY order_total DESC
LIMIT 15;

-- 2. CTE (WITH clause): Regional share of total sales & profit
WITH regional_totals AS (
    SELECT
        l.region,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.sales) AS region_sales,
        SUM(oi.profit) AS region_profit
    FROM order_items oi
    INNER JOIN orders o ON oi.order_id = o.order_id
    INNER JOIN locations l ON o.location_id = l.location_id
    GROUP BY l.region
),
overall AS (
    SELECT SUM(region_sales) AS grand_sales, SUM(region_profit) AS grand_profit
    FROM regional_totals
)
SELECT
    rt.region,
    rt.total_orders,
    ROUND(rt.region_sales, 2) AS total_sales,
    ROUND(rt.region_sales * 100.0 / ov.grand_sales, 2) AS sales_share_pct,
    ROUND(rt.region_profit, 2) AS total_profit,
    ROUND(rt.region_profit * 100.0 / ov.grand_profit, 2) AS profit_share_pct
FROM regional_totals rt
CROSS JOIN overall ov
ORDER BY total_sales DESC;

-- 3. Window Functions (ROW_NUMBER, RANK): Rank sub-categories inside each category by profit
WITH subcat_metrics AS (
    SELECT
        p.category,
        p.sub_category,
        ROUND(SUM(oi.sales), 2) AS total_sales,
        ROUND(SUM(oi.profit), 2) AS total_profit
    FROM order_items oi
    INNER JOIN products p ON oi.product_key = p.product_key
    GROUP BY p.category, p.sub_category
)
SELECT
    category,
    sub_category,
    total_sales,
    total_profit,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_profit DESC) AS row_num_in_cat,
    RANK() OVER (ORDER BY total_profit DESC) AS overall_profit_rank
FROM subcat_metrics
ORDER BY category, row_num_in_cat;

-- 4. Window Functions (LAG, LEAD, Running Total): Yearly revenue trajectory & YoY delta
WITH yearly_sales AS (
    SELECT
        o.order_year,
        ROUND(SUM(oi.sales), 2) AS annual_sales,
        ROUND(SUM(oi.profit), 2) AS annual_profit
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_year
)
SELECT
    order_year,
    annual_sales,
    LAG(annual_sales) OVER (ORDER BY order_year) AS prev_year_sales,
    LEAD(annual_sales) OVER (ORDER BY order_year) AS next_year_sales,
    ROUND(
        (annual_sales - LAG(annual_sales) OVER (ORDER BY order_year)) * 100.0
        / NULLIF(LAG(annual_sales) OVER (ORDER BY order_year), 0),
        2
    ) AS yoy_sales_growth_pct,
    ROUND(SUM(annual_sales) OVER (ORDER BY order_year), 2) AS cumulative_sales
FROM yearly_sales
ORDER BY order_year;

-- 5. Querying reusable SQL Views defined in 01_schema_and_views.sql
SELECT * FROM v_monthly_sales LIMIT 12;

SELECT
    customer_id,
    customer_name,
    segment,
    total_orders,
    total_sales,
    total_profit
FROM v_customer_summary
ORDER BY total_sales DESC
LIMIT 10;
