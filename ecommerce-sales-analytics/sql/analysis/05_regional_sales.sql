SELECT delivery_state,COUNT(*) AS delivered_orders,SUM(subtotal) AS item_sales,SUM(final_amount) AS delivered_order_value,
 COUNT(DISTINCT customer_id) AS purchasing_customers,ROUND(AVG(final_amount),2) AS aov
FROM orders WHERE order_status='Delivered' GROUP BY delivery_state ORDER BY item_sales DESC;
