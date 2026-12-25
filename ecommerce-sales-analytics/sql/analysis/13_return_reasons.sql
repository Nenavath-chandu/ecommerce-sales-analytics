-- Returns table is return-event grain, not units. Avoid double-subtracting payment refunds.
SELECT return_reason,COUNT(*) AS return_records,
 SUM(CASE WHEN return_status='Refund Completed' THEN 1 ELSE 0 END) AS completed_refunds,
 SUM(CASE WHEN return_status='Refund Completed' THEN refund_amount ELSE 0 END) AS completed_item_refunds
FROM `returns` GROUP BY return_reason ORDER BY return_records DESC;
