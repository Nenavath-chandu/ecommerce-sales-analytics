SELECT product_id,product_name,category,SUM(quantity) AS units,SUM(item_revenue) AS item_sales,SUM(profit) AS gross_profit,
 ROUND(100.0*SUM(profit)/NULLIF(SUM(item_revenue),0),2) AS margin_pct,
 COUNT(DISTINCT order_id) AS delivered_orders
FROM v_delivered_item GROUP BY product_id,product_name,category ORDER BY gross_profit DESC,product_id;
