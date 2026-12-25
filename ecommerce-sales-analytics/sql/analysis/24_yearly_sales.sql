SELECT YEAR(order_date) AS year,COUNT(*) AS total_orders,
 SUM(CASE WHEN order_status='Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
 SUM(CASE WHEN order_status='Delivered' THEN final_amount ELSE 0 END) AS delivered_order_value,
 SUM(CASE WHEN order_status='Delivered' THEN subtotal ELSE 0 END) AS item_sales
FROM orders GROUP BY YEAR(order_date) ORDER BY year;
