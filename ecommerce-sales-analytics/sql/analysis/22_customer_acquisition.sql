SELECT c.acquisition_channel,COUNT(*) AS registered_customers,
 SUM(CASE WHEN r.frequency>0 THEN 1 ELSE 0 END) AS delivered_customers,
 SUM(CASE WHEN r.frequency>1 THEN 1 ELSE 0 END) AS repeat_customers,
 SUM(r.monetary) AS item_sales
FROM customers c JOIN v_rfm r ON c.customer_id=r.customer_id GROUP BY c.acquisition_channel ORDER BY item_sales DESC;
