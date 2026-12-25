-- Illustrative audit queries; pipeline checks all nine tables before loading.
SELECT COUNT(*) AS rows_loaded, COUNT(DISTINCT customer_id) AS unique_ids FROM stg_customers;
SELECT customer_id, COUNT(*) AS occurrences FROM stg_customers GROUP BY customer_id HAVING COUNT(*) > 1;
SELECT SUM(CASE WHEN NULLIF(TRIM(age),'') IS NULL THEN 1 ELSE 0 END) AS missing_age,
       SUM(CASE WHEN NULLIF(TRIM(preferred_device),'') IS NULL THEN 1 ELSE 0 END) AS missing_device
FROM stg_customers;
SELECT i.order_item_id FROM stg_order_items i LEFT JOIN stg_orders o ON i.order_id=o.order_id WHERE o.order_id IS NULL;
SELECT order_status, COUNT(*) AS orders FROM stg_orders GROUP BY order_status;
