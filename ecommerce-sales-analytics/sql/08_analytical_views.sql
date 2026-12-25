-- Reusable views: one row per order, one row per delivered line, one row per customer.
CREATE OR REPLACE VIEW v_order AS
SELECT o.*, c.gender,c.age_group,c.state AS customer_state,c.acquisition_channel,
       p.payment_method,p.payment_status,p.amount_paid,p.refund_amount,p.transaction_fee,
       p.amount_paid-p.refund_amount AS net_collections,
       s.warehouse_city,s.actual_delivery_date,s.expected_delivery_date,s.dispatch_date,s.delayed_flag
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
LEFT JOIN payments p ON o.order_id=p.order_id
LEFT JOIN shipments s ON o.order_id=s.order_id;

CREATE OR REPLACE VIEW v_delivered_item AS
SELECT i.*,o.customer_id,o.order_date,o.delivery_state,p.product_name,p.category,p.brand,p.subcategory
FROM order_items i JOIN orders o ON i.order_id=o.order_id JOIN products p ON i.product_id=p.product_id
WHERE o.order_status='Delivered';

CREATE OR REPLACE VIEW v_rfm AS
WITH metrics AS (
 SELECT customer_id,DATEDIFF('2025-12-31',MAX(order_date)) AS recency_days,
        COUNT(*) AS frequency,SUM(subtotal) AS monetary
 FROM orders WHERE order_status='Delivered' AND order_date<='2025-12-31' GROUP BY customer_id
), scored AS (
 SELECT metrics.*,
 NTILE(5) OVER (ORDER BY recency_days DESC,customer_id) AS r_score,
 CASE WHEN frequency>=10 THEN 5 WHEN frequency>=6 THEN 4 WHEN frequency>=3 THEN 3 WHEN frequency>=2 THEN 2 ELSE 1 END AS f_score,
 NTILE(5) OVER (ORDER BY monetary,customer_id) AS m_score
 FROM metrics
), segments AS (
 SELECT scored.*,CASE
 WHEN r_score>=4 AND f_score>=4 AND m_score>=4 THEN 'Champions'
 WHEN r_score<=2 AND f_score>=3 THEN 'At Risk'
 WHEN r_score>=3 AND f_score>=3 THEN 'Loyal'
 WHEN r_score>=4 AND f_score<=2 THEN 'Promising'
 WHEN r_score<=2 THEN 'Hibernating'
 ELSE 'Developing' END AS segment
 FROM scored
)
SELECT c.customer_id,c.state,c.acquisition_channel,s.recency_days,COALESCE(s.frequency,0) AS frequency,
       COALESCE(s.monetary,0) AS monetary,s.r_score,s.f_score,s.m_score,
       COALESCE(s.segment,'No delivered orders') AS segment
FROM customers c LEFT JOIN segments s ON c.customer_id=s.customer_id;
