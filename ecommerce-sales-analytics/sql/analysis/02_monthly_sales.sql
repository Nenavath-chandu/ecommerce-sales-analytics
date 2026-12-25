WITH m AS (
 SELECT DATE_FORMAT(order_date,'%Y-%m-01') AS month_start,COUNT(*) AS delivered_orders,
 SUM(final_amount) AS delivered_order_value,SUM(subtotal) AS item_sales
 FROM orders WHERE order_status='Delivered' GROUP BY DATE_FORMAT(order_date,'%Y-%m-01')
), i AS (
 SELECT DATE_FORMAT(order_date,'%Y-%m-01') AS month_start,SUM(profit) AS gross_profit,SUM(quantity) AS units
 FROM v_delivered_item GROUP BY DATE_FORMAT(order_date,'%Y-%m-01')
), lagged AS (
 SELECT m.*,i.gross_profit,i.units,LAG(m.item_sales) OVER(ORDER BY m.month_start) AS previous_month,
 LAG(m.item_sales,12) OVER(ORDER BY m.month_start) AS previous_year
 FROM m JOIN i ON m.month_start=i.month_start
)
SELECT *,ROUND(100.0*(item_sales-previous_month)/NULLIF(previous_month,0),2) AS mom_pct,
 ROUND(100.0*(item_sales-previous_year)/NULLIF(previous_year,0),2) AS yoy_pct
FROM lagged ORDER BY month_start;
