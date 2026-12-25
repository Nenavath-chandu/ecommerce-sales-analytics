-- Compare distinct order-product pairs with a return request; no line-level return_id link.
WITH purchased AS (
 SELECT DISTINCT i.order_id,i.product_id,p.category
 FROM order_items i JOIN orders o ON i.order_id=o.order_id JOIN products p ON i.product_id=p.product_id
 WHERE o.order_status IN ('Delivered','Returned')
), ret AS (SELECT DISTINCT order_id,product_id FROM `returns`)
SELECT p.category,COUNT(*) AS fulfilled_order_product_pairs,
 COUNT(r.order_id) AS requested_return_pairs,
 ROUND(100.0*COUNT(r.order_id)/NULLIF(COUNT(*),0),2) AS request_rate_pct
FROM purchased p LEFT JOIN ret r ON p.order_id=r.order_id AND p.product_id=r.product_id
GROUP BY p.category ORDER BY request_rate_pct DESC;
