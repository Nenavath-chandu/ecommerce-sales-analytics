-- Association at order/category level: support and directed confidence/lift.
WITH basket AS (SELECT DISTINCT order_id,category FROM v_delivered_item),
 category_count AS (SELECT category,COUNT(*) AS orders_with_category FROM basket GROUP BY category),
 pairs AS (
 SELECT a.category AS category_a,b.category AS category_b,COUNT(*) AS pair_orders
 FROM basket a JOIN basket b ON a.order_id=b.order_id AND a.category<b.category
 GROUP BY a.category,b.category
 ), total AS (SELECT COUNT(DISTINCT order_id) AS n FROM basket)
SELECT p.*,a.orders_with_category AS orders_a,b.orders_with_category AS orders_b,
 ROUND(100.0*p.pair_orders/NULLIF(t.n,0),2) AS support_pct,
 ROUND(100.0*p.pair_orders/NULLIF(a.orders_with_category,0),2) AS confidence_a_to_b_pct,
 ROUND(1.0*p.pair_orders*t.n/NULLIF(1.0*a.orders_with_category*b.orders_with_category,0),3) AS lift
FROM pairs p JOIN category_count a ON p.category_a=a.category JOIN category_count b ON p.category_b=b.category CROSS JOIN total t
WHERE p.pair_orders>=50 ORDER BY lift DESC,pair_orders DESC;
