SELECT warehouse_city,COUNT(*) AS completed_shipments,SUM(delayed_flag) AS delayed_shipments,
 ROUND(100.0*AVG(delayed_flag),2) AS delay_pct,
 ROUND(AVG(DATEDIFF(actual_delivery_date,dispatch_date)),2) AS avg_transit_days
FROM shipments WHERE actual_delivery_date IS NOT NULL GROUP BY warehouse_city ORDER BY delay_pct DESC;
