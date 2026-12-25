WITH s AS (
 SELECT segment,COUNT(*) AS customers,SUM(monetary) AS item_sales, SUM(frequency) AS delivered_orders,
 ROUND(AVG(recency_days),1) AS avg_recency_days FROM v_rfm GROUP BY segment
)
SELECT *,ROUND(100.0*customers/NULLIF(SUM(customers) OVER(),0),2) AS registered_share_pct,
 CASE WHEN segment<>'No delivered orders' THEN ROUND(100.0*customers/NULLIF(SUM(CASE WHEN segment<>'No delivered orders' THEN customers ELSE 0 END) OVER(),0),2) END AS purchaser_share_pct,
 ROUND(100.0*item_sales/NULLIF(SUM(item_sales) OVER(),0),2) AS sales_share_pct
FROM s ORDER BY item_sales DESC;
