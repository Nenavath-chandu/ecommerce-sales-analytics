WITH c AS (
 SELECT YEAR(order_date) AS year,customer_id,COUNT(*) AS delivered_orders
 FROM orders WHERE order_status='Delivered' GROUP BY YEAR(order_date),customer_id
)
SELECT year,COUNT(*) AS purchasing_customers,SUM(CASE WHEN delivered_orders>1 THEN 1 ELSE 0 END) AS repeat_customers
FROM c GROUP BY year ORDER BY year;
