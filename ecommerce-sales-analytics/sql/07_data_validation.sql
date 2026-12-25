-- Zero means each hard check passes. The recorded-duration discrepancy is a warning.
SELECT 'order_subtotal_reconciliation' AS check_name, COUNT(*) AS violations
FROM orders o LEFT JOIN (SELECT order_id,SUM(item_revenue) AS line_sales FROM order_items GROUP BY order_id) i ON i.order_id=o.order_id
WHERE i.order_id IS NULL OR ABS(o.subtotal-i.line_sales)>0.50
UNION ALL SELECT 'line_profit_reconciliation',COUNT(*) FROM order_items WHERE ABS(profit-(item_revenue-item_cost))>0.01
UNION ALL SELECT 'line_sales_reconciliation',COUNT(*) FROM order_items WHERE ABS(item_revenue-ROUND(quantity*unit_price*(1-discount_percentage/100.0),2))>0.01
UNION ALL SELECT 'order_total_reconciliation',COUNT(*) FROM orders WHERE ABS(final_amount-(subtotal+shipping_fee+tax_amount))>0.51
UNION ALL SELECT 'payment_missing',COUNT(*) FROM orders o LEFT JOIN payments p ON o.order_id=p.order_id WHERE p.payment_id IS NULL
UNION ALL SELECT 'refund_exceeds_payment',COUNT(*) FROM payments WHERE refund_amount>amount_paid OR refund_amount<0
UNION ALL SELECT 'paid_exceeds_order',COUNT(*) FROM payments p JOIN orders o ON p.order_id=o.order_id WHERE p.amount_paid>o.final_amount+0.01
UNION ALL SELECT 'shipment_date_sequence',COUNT(*) FROM shipments WHERE expected_delivery_date<dispatch_date OR actual_delivery_date<dispatch_date
UNION ALL SELECT 'delay_flag_mismatch',COUNT(*) FROM shipments WHERE actual_delivery_date IS NOT NULL AND delayed_flag<>CASE WHEN actual_delivery_date>expected_delivery_date THEN 1 ELSE 0 END
UNION ALL SELECT 'warning_recorded_duration_mismatch',COUNT(*) FROM shipments WHERE actual_delivery_date IS NOT NULL AND delivery_days<>DATEDIFF(actual_delivery_date,dispatch_date)
UNION ALL SELECT 'return_customer_mismatch',COUNT(*) FROM `returns` r JOIN orders o ON r.order_id=o.order_id WHERE r.customer_id<>o.customer_id
UNION ALL SELECT 'review_customer_mismatch',COUNT(*) FROM customer_reviews r JOIN orders o ON r.order_id=o.order_id WHERE r.customer_id<>o.customer_id
UNION ALL SELECT 'warning_return_event_nonfulfilled_order',COUNT(*) FROM `returns` r JOIN orders o ON r.order_id=o.order_id WHERE o.order_status NOT IN ('Delivered','Returned')
UNION ALL SELECT 'warning_completed_item_refund_no_payment_refund',COUNT(*) FROM `returns` r JOIN payments p ON r.order_id=p.order_id WHERE r.return_status='Refund Completed' AND p.refund_amount=0
UNION ALL SELECT 'warning_item_before_catalogue_launch',COUNT(*) FROM order_items i JOIN orders o ON i.order_id=o.order_id JOIN products p ON i.product_id=p.product_id WHERE o.order_date<p.product_launch_date;
