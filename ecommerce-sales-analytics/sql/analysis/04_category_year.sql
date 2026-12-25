SELECT YEAR(order_date) AS year,category,SUM(item_revenue) AS item_sales,SUM(profit) AS gross_profit,SUM(quantity) AS units
FROM v_delivered_item GROUP BY YEAR(order_date),category ORDER BY year,category;
