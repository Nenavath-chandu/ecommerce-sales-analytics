WITH c AS (
 SELECT category,SUM(item_revenue) AS item_sales,SUM(profit) AS gross_profit,SUM(quantity) AS units,
 COUNT(DISTINCT order_id) AS delivered_orders FROM v_delivered_item GROUP BY category
), ranked AS (
 SELECT c.*,SUM(item_sales) OVER() AS total_sales,
 SUM(item_sales) OVER(ORDER BY item_sales DESC,category ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_sales,
 DENSE_RANK() OVER(ORDER BY item_sales DESC) AS sales_rank FROM c
)
SELECT category,item_sales,gross_profit,units,delivered_orders,sales_rank,
 ROUND(100.0*gross_profit/NULLIF(item_sales,0),2) AS margin_pct,
 ROUND(100.0*item_sales/NULLIF(total_sales,0),2) AS contribution_pct,
 ROUND(100.0*cumulative_sales/NULLIF(total_sales,0),2) AS cumulative_pct
FROM ranked ORDER BY sales_rank,category;
