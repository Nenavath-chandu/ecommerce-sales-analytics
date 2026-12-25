-- Different accounting scopes: compare only, never sum both as deductions.
WITH r AS (
 SELECT order_id,SUM(CASE WHEN return_status='Refund Completed' THEN refund_amount ELSE 0 END) AS completed_item_refunds
 FROM `returns` GROUP BY order_id
)
SELECT o.order_status,COUNT(*) AS orders,SUM(p.refund_amount) AS payment_refunds,
 SUM(COALESCE(r.completed_item_refunds,0)) AS completed_item_refunds,
 SUM(p.refund_amount)-SUM(COALESCE(r.completed_item_refunds,0)) AS scope_difference
FROM orders o JOIN payments p ON o.order_id=p.order_id LEFT JOIN r ON o.order_id=r.order_id GROUP BY o.order_status ORDER BY o.order_status;
