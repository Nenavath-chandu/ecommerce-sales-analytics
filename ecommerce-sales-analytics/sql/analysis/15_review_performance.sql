-- One order mean rating, verified reviews only, prevents over-representing multi-review orders.
WITH order_reviews AS (
 SELECT order_id,AVG(rating) AS mean_rating FROM customer_reviews WHERE verified_purchase=1 GROUP BY order_id
)
SELECT CASE WHEN s.delayed_flag=1 THEN 'Delayed' ELSE 'On time' END AS delivery_group,
 COUNT(*) AS reviewed_orders,AVG(r.mean_rating) AS average_rating,
 SUM(r.mean_rating) AS rating_sum,SUM(r.mean_rating*r.mean_rating) AS rating_sum_squares,
 SUM(CASE WHEN r.mean_rating<=2 THEN 1 ELSE 0 END) AS low_rating_orders
FROM order_reviews r JOIN shipments s ON r.order_id=s.order_id
WHERE s.actual_delivery_date IS NOT NULL GROUP BY s.delayed_flag ORDER BY delivery_group;
