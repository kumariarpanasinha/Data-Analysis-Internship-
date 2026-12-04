-- Task 2 (Day 7-8): SQL Fundamentals
-- Covers: SELECT, WHERE, ORDER BY, LIMIT, GROUP BY, HAVING, INNER JOIN, LEFT JOIN

-- 1. SELECT, WHERE, ORDER BY, LIMIT: Top 10 highest-value Technology line items in 2018
SELECT
    o.order_id,
    o.order_date,
    p.product_name,
    oi.quantity,
    ROUND(oi.sales, 2) AS sales,
    ROUND(oi.profit, 2) AS profit
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN products p ON oi.product_key = p.product_key
WHERE p.category = 'Technology'
  AND o.order_year = 2018
ORDER BY oi.sales DESC
LIMIT 10;

-- 2. WHERE with pattern matching & range filtering: High-discount loss orders
SELECT
    o.order_id,
    c.customer_name,
    l.state,
    p.sub_category,
    oi.discount,
    ROUND(oi.sales, 2) AS sales,
    ROUND(oi.profit, 2) AS profit
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN locations l ON o.location_id = l.location_id
INNER JOIN products p ON oi.product_key = p.product_key
WHERE oi.discount >= 0.40
  AND oi.profit < 0
ORDER BY oi.profit ASC
LIMIT 10;

-- 3. GROUP BY & HAVING: States with total sales > $50,000
SELECT
    l.state,
    l.region,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / SUM(oi.sales), 2) AS profit_margin_pct
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN locations l ON o.location_id = l.location_id
GROUP BY l.state, l.region
HAVING SUM(oi.sales) > 50000
ORDER BY total_sales DESC;

-- 4. GROUP BY & HAVING: Sub-categories with average discount > 18%
SELECT
    p.category,
    p.sub_category,
    COUNT(*) AS line_items,
    ROUND(AVG(oi.discount) * 100.0, 2) AS avg_discount_pct,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
INNER JOIN products p ON oi.product_key = p.product_key
GROUP BY p.category, p.sub_category
HAVING AVG(oi.discount) > 0.18
ORDER BY avg_discount_pct DESC;

-- 5. Multi-table INNER JOIN: Category performance by customer segment
SELECT
    c.segment,
    p.category,
    COUNT(DISTINCT o.order_id) AS orders,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN products p ON oi.product_key = p.product_key
GROUP BY c.segment, p.category
ORDER BY c.segment, total_sales DESC;

-- 6. LEFT JOIN: Check all customers and whether they placed orders in 2018
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    COUNT(DISTINCT o2018.order_id) AS orders_in_2018,
    ROUND(COALESCE(SUM(oi.sales), 0), 2) AS sales_in_2018
FROM customers c
LEFT JOIN orders o2018
    ON c.customer_id = o2018.customer_id
   AND o2018.order_year = 2018
LEFT JOIN order_items oi
    ON o2018.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY orders_in_2018 ASC, c.customer_name ASC
LIMIT 15;
