WITH sequenced AS (
 SELECT customer_id,order_id,order_date,
 LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date,order_id) AS previous_purchase
 FROM orders WHERE order_status='Delivered'
), gaps AS (
 SELECT customer_id,DATEDIFF(order_date,previous_purchase) AS gap_days FROM sequenced WHERE previous_purchase IS NOT NULL
), customer_gaps AS (
 SELECT customer_id,AVG(gap_days) AS mean_gap FROM gaps GROUP BY customer_id
)
SELECT r.segment,COUNT(*) AS repeat_customers,ROUND(AVG(g.mean_gap),2) AS mean_customer_gap_days
FROM customer_gaps g JOIN v_rfm r ON g.customer_id=r.customer_id GROUP BY r.segment ORDER BY mean_customer_gap_days;
