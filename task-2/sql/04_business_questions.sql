-- Task 2 (Day 11-13): 10 Business Questions Answered with SQL

-- Q1: What are the Top 5 products by total sales?
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
INNER JOIN products p ON oi.product_key = p.product_key
GROUP BY p.product_key, p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_sales DESC
LIMIT 5;

-- Q2: What is the monthly sales & profit trend with Month-over-Month (MoM) growth %?
SELECT
    order_year_month,
    total_orders,
    total_sales,
    total_profit,
    profit_margin_pct,
    LAG(total_sales) OVER (ORDER BY order_year_month) AS prev_month_sales,
    ROUND(
        (total_sales - LAG(total_sales) OVER (ORDER BY order_year_month)) * 100.0
        / NULLIF(LAG(total_sales) OVER (ORDER BY order_year_month), 0),
        2
    ) AS mom_growth_pct
FROM v_monthly_sales
ORDER BY order_year_month;

-- Q3: How are customers segmented by lifetime spend (Platinum, Gold, Silver, Bronze)?
WITH customer_tiers AS (
    SELECT
        customer_id,
        customer_name,
        segment,
        total_orders,
        total_sales,
        total_profit,
        CASE
            WHEN total_sales >= 10000 THEN 'Platinum ($10K+)'
            WHEN total_sales >= 5000  THEN 'Gold ($5K-$9.9K)'
            WHEN total_sales >= 1000  THEN 'Silver ($1K-$4.9K)'
            ELSE 'Bronze (<$1K)'
        END AS spend_tier
    FROM v_customer_summary
)
SELECT
    spend_tier,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_sales), 2) AS tier_sales,
    ROUND(SUM(total_profit), 2) AS tier_profit,
    ROUND(AVG(total_sales), 2) AS avg_customer_spend,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer
FROM customer_tiers
GROUP BY spend_tier
ORDER BY tier_sales DESC;

-- Q4: Which are the Top 3 most profitable products within each category?
WITH ranked_products AS (
    SELECT
        category,
        sub_category,
        product_name,
        total_sales,
        total_profit,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_profit DESC) AS rank_in_category
    FROM v_product_performance
)
SELECT
    category,
    rank_in_category,
    sub_category,
    product_name,
    total_sales,
    total_profit
FROM ranked_products
WHERE rank_in_category <= 3
ORDER BY category, rank_in_category;

-- Q5: Which sub-categories are net loss-makers and what are their average discounts?
SELECT
    p.category,
    p.sub_category,
    COUNT(oi.row_id) AS line_items,
    ROUND(AVG(oi.discount) * 100.0, 2) AS avg_discount_pct,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
INNER JOIN products p ON oi.product_key = p.product_key
GROUP BY p.category, p.sub_category
HAVING SUM(oi.profit) < 0
ORDER BY total_profit ASC;

-- Q6: How do regions and customer segments combine in terms of sales and profit margin?
SELECT
    l.region,
    c.segment,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / SUM(oi.sales), 2) AS profit_margin_pct
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN locations l ON o.location_id = l.location_id
INNER JOIN customers c ON o.customer_id = c.customer_id
GROUP BY l.region, c.segment
ORDER BY l.region, total_sales DESC;

-- Q7: How does shipping mode affect delivery speed, order volume, and profit?
SELECT
    o.ship_mode,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(AVG(o.shipping_days), 2) AS avg_shipping_days,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / SUM(oi.sales), 2) AS profit_margin_pct
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.ship_mode
ORDER BY orders DESC;

-- Q8: Which are the Top 10 states by total sales, and how profitable are they?
SELECT
    l.state,
    l.region,
    COUNT(DISTINCT o.order_id) AS orders,
    COUNT(DISTINCT o.customer_id) AS customers,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / SUM(oi.sales), 2) AS profit_margin_pct
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN locations l ON o.location_id = l.location_id
GROUP BY l.state, l.region
ORDER BY total_sales DESC
LIMIT 10;

-- Q9: What is the Year-over-Year (YoY) sales growth for each product category?
WITH cat_yearly AS (
    SELECT
        p.category,
        o.order_year,
        ROUND(SUM(oi.sales), 2) AS yearly_sales,
        ROUND(SUM(oi.profit), 2) AS yearly_profit
    FROM order_items oi
    INNER JOIN orders o ON oi.order_id = o.order_id
    INNER JOIN products p ON oi.product_key = p.product_key
    GROUP BY p.category, o.order_year
)
SELECT
    category,
    order_year,
    yearly_sales,
    yearly_profit,
    LAG(yearly_sales) OVER (PARTITION BY category ORDER BY order_year) AS prev_year_sales,
    ROUND(
        (yearly_sales - LAG(yearly_sales) OVER (PARTITION BY category ORDER BY order_year)) * 100.0
        / NULLIF(LAG(yearly_sales) OVER (PARTITION BY category ORDER BY order_year), 0),
        2
    ) AS yoy_growth_pct
FROM cat_yearly
ORDER BY category, order_year;

-- Q10: How do discount bands impact average profit, total profit, and loss rate?
SELECT
    CASE
        WHEN discount = 0 THEN '0% (No Discount)'
        WHEN discount <= 0.20 THEN '1-20% (Low)'
        WHEN discount <= 0.40 THEN '21-40% (Medium)'
        ELSE '>40% (High)'
    END AS discount_band,
    COUNT(*) AS line_items,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(CASE WHEN is_profitable = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS loss_item_pct
FROM order_items
GROUP BY discount_band
ORDER BY MIN(discount);
