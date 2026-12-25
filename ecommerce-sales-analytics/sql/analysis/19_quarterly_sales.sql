SELECT YEAR(order_date) AS year,QUARTER(order_date) AS quarter,
 COUNT(*) AS delivered_orders,SUM(subtotal) AS item_sales,
 SUM(CASE WHEN MONTH(order_date) IN (3,6,9,12) THEN subtotal ELSE 0 END) AS quarter_end_month_sales,
 ROUND(100.0*SUM(CASE WHEN MONTH(order_date) IN (3,6,9,12) THEN subtotal ELSE 0 END)/NULLIF(SUM(subtotal),0),2) AS end_month_share_pct
FROM orders WHERE order_status='Delivered' GROUP BY YEAR(order_date),QUARTER(order_date) ORDER BY year,quarter;
