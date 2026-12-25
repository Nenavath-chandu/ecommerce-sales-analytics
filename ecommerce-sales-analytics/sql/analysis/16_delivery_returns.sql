SELECT CASE WHEN s.delayed_flag=1 THEN 'Delayed' ELSE 'On time' END AS delivery_group,
 COUNT(*) AS completed_shipments,SUM(CASE WHEN o.order_status='Returned' THEN 1 ELSE 0 END) AS returned_orders,
 ROUND(100.0*AVG(CASE WHEN o.order_status='Returned' THEN 1 ELSE 0 END),2) AS return_rate_pct
FROM shipments s JOIN orders o ON s.order_id=o.order_id WHERE s.actual_delivery_date IS NOT NULL
GROUP BY s.delayed_flag ORDER BY delivery_group;
