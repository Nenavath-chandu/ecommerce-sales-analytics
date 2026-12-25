-- Run in MySQL 8 with the full portfolio database selected in Workbench.
-- EXPLAIN ANALYZE executes the SELECT; compare actual rows, timings and indexes.
EXPLAIN ANALYZE
SELECT customer_id,COUNT(*) AS delivered_orders,SUM(subtotal) AS item_sales
FROM orders WHERE order_status='Delivered' AND order_date>='2025-01-01'
AND order_date<'2026-01-01' GROUP BY customer_id;

SHOW INDEX FROM orders;
SHOW INDEX FROM order_items;
-- Avoid wrapping indexed dates in functions in WHERE; use half-open date filters.
-- Composite index (order_status, order_date) serves the range filter.
-- Do not claim a performance improvement without measuring before/after in your MySQL environment.
