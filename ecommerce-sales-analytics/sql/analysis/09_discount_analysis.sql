WITH b AS (
 SELECT CASE WHEN discount_percentage=0 THEN '0%' WHEN discount_percentage<=10 THEN '0–10%' WHEN discount_percentage<=20 THEN '10–20%' ELSE '20%+' END AS discount_band,
 item_revenue,profit,quantity FROM v_delivered_item
)
SELECT discount_band,COUNT(*) AS line_items,SUM(quantity) AS units,SUM(item_revenue) AS item_sales,SUM(profit) AS gross_profit,
 ROUND(100.0*SUM(profit)/NULLIF(SUM(item_revenue),0),2) AS margin_pct,
 SUM(CASE WHEN profit<0 THEN 1 ELSE 0 END) AS loss_making_lines FROM b GROUP BY discount_band ORDER BY discount_band;
