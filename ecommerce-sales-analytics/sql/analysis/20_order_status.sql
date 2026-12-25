SELECT order_status,COUNT(*) AS order_records,SUM(final_amount) AS recorded_order_value FROM orders GROUP BY order_status ORDER BY order_records DESC;
