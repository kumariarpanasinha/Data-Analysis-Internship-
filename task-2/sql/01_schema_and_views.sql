-- Task 2: Normalized Relational Schema & Reusable Views (SQLite)
-- Source dataset: task-1/data/superstore_cleaned.csv

PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS v_product_performance;
DROP VIEW IF EXISTS v_customer_summary;
DROP VIEW IF EXISTS v_monthly_sales;
DROP VIEW IF EXISTS v_order_details;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS locations;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id   TEXT PRIMARY KEY,
    customer_name TEXT NOT NULL,
    segment       TEXT NOT NULL
);

CREATE TABLE locations (
    location_id INTEGER PRIMARY KEY AUTOINCREMENT,
    postal_code TEXT NOT NULL,
    city        TEXT NOT NULL,
    state       TEXT NOT NULL,
    region      TEXT NOT NULL,
    country     TEXT NOT NULL,
    UNIQUE (postal_code, city, state, region, country)
);

CREATE TABLE products (
    product_key  INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id   TEXT NOT NULL,
    product_name TEXT NOT NULL,
    category     TEXT NOT NULL,
    sub_category TEXT NOT NULL,
    UNIQUE (product_id, product_name, category, sub_category)
);

CREATE TABLE orders (
    order_id         TEXT PRIMARY KEY,
    order_date       DATE NOT NULL,
    ship_date        DATE NOT NULL,
    ship_mode        TEXT NOT NULL,
    customer_id      TEXT NOT NULL,
    location_id      INTEGER NOT NULL,
    order_year       INTEGER NOT NULL,
    order_month      INTEGER NOT NULL,
    order_year_month TEXT NOT NULL,
    order_quarter    TEXT NOT NULL,
    shipping_days    INTEGER NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (location_id) REFERENCES locations (location_id)
);

CREATE TABLE order_items (
    row_id        INTEGER PRIMARY KEY,
    order_id      TEXT NOT NULL,
    product_key   INTEGER NOT NULL,
    sales         REAL NOT NULL,
    quantity      INTEGER NOT NULL,
    discount      REAL NOT NULL,
    profit        REAL NOT NULL,
    profit_margin REAL NOT NULL,
    is_profitable INTEGER NOT NULL CHECK (is_profitable IN (0, 1)),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (product_key) REFERENCES products (product_key)
);

CREATE INDEX idx_orders_date ON orders (order_date);
CREATE INDEX idx_orders_year_month ON orders (order_year_month);
CREATE INDEX idx_orders_customer ON orders (customer_id);
CREATE INDEX idx_orders_location ON orders (location_id);
CREATE INDEX idx_items_order ON order_items (order_id);
CREATE INDEX idx_items_product ON order_items (product_key);

-- View 1: Denormalized order line-item view joining all 5 tables
CREATE VIEW v_order_details AS
SELECT
    oi.row_id,
    o.order_id,
    o.order_date,
    o.ship_date,
    o.ship_mode,
    o.order_year,
    o.order_month,
    o.order_year_month,
    o.order_quarter,
    o.shipping_days,
    c.customer_id,
    c.customer_name,
    c.segment,
    l.postal_code,
    l.city,
    l.state,
    l.region,
    l.country,
    p.product_key,
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    oi.sales,
    oi.quantity,
    oi.discount,
    oi.profit,
    oi.profit_margin,
    oi.is_profitable
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN locations l ON o.location_id = l.location_id
INNER JOIN products p ON oi.product_key = p.product_key;

-- View 2: Monthly sales & profit summary
CREATE VIEW v_monthly_sales AS
SELECT
    o.order_year_month,
    o.order_year,
    o.order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_units,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / NULLIF(SUM(oi.sales), 0), 2) AS profit_margin_pct
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_year_month, o.order_year, o.order_month
ORDER BY o.order_year_month;

-- View 3: Customer lifetime spend & order summary
CREATE VIEW v_customer_summary AS
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.row_id) AS total_line_items,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(AVG(oi.discount) * 100.0, 2) AS avg_discount_pct,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.segment;

-- View 4: Product sales & profitability summary
CREATE VIEW v_product_performance AS
SELECT
    p.product_key,
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    COUNT(oi.row_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.profit), 2) AS total_profit,
    ROUND(SUM(oi.profit) * 100.0 / NULLIF(SUM(oi.sales), 0), 2) AS profit_margin_pct
FROM products p
INNER JOIN order_items oi ON p.product_key = oi.product_key
GROUP BY p.product_key, p.product_id, p.product_name, p.category, p.sub_category;
