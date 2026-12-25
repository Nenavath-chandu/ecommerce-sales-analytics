WITH item AS (
 SELECT SUM(item_revenue) AS item_sales,SUM(profit) AS gross_profit,SUM(quantity) AS units FROM v_delivered_item
), purchase AS (
 SELECT customer_id,COUNT(*) AS n FROM orders WHERE order_status='Delivered' GROUP BY customer_id
), cust AS (
 SELECT COUNT(*) AS purchasing_customers,SUM(CASE WHEN n>1 THEN 1 ELSE 0 END) AS repeat_customers FROM purchase
), ord AS (
 SELECT COUNT(*) AS total_orders,SUM(CASE WHEN order_status='Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
 SUM(CASE WHEN order_status='Delivered' THEN final_amount ELSE 0 END) AS delivered_order_value,
 SUM(CASE WHEN order_status='Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
 SUM(CASE WHEN order_status='Returned' THEN 1 ELSE 0 END) AS returned_orders
 FROM orders
), pay AS (
 SELECT SUM(amount_paid) AS gross_collections,SUM(refund_amount) AS refunds,SUM(amount_paid-refund_amount) AS net_collections,
 SUM(transaction_fee) AS payment_fees FROM payments
), ship AS (
 SELECT COUNT(*) AS completed_shipments,SUM(delayed_flag) AS delayed_shipments FROM shipments WHERE actual_delivery_date IS NOT NULL
)
SELECT ord.*,item.*,cust.*,pay.*,ship.*,
 (SELECT COUNT(*) FROM customers) AS registered_customers,
 ROUND(delivered_order_value/NULLIF(delivered_orders,0),2) AS aov,
 ROUND(100.0*gross_profit/NULLIF(item_sales,0),2) AS gross_margin_pct,
 ROUND(100.0*repeat_customers/NULLIF(purchasing_customers,0),2) AS repeat_customer_pct,
 ROUND(100.0*delayed_shipments/NULLIF(completed_shipments,0),2) AS delay_pct
FROM ord CROSS JOIN item CROSS JOIN cust CROSS JOIN pay CROSS JOIN ship;
