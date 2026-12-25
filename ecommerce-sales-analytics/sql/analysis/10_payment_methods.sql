SELECT payment_method,COUNT(*) AS payment_records,
 SUM(CASE WHEN payment_status='Success' THEN 1 ELSE 0 END) AS successful_records,
 SUM(CASE WHEN payment_status='Failed' THEN 1 ELSE 0 END) AS failed_records,
 SUM(amount_paid) AS gross_collections,SUM(refund_amount) AS refunds,
 SUM(amount_paid-refund_amount) AS net_collections,SUM(transaction_fee) AS fees,
 ROUND(100.0*AVG(CASE WHEN payment_status='Failed' THEN 1 ELSE 0 END),2) AS failed_record_pct
FROM payments GROUP BY payment_method ORDER BY net_collections DESC;
