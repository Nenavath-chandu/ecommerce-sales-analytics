SELECT return_status,COUNT(*) AS return_records,SUM(refund_amount) AS recorded_refund_amount
FROM `returns` GROUP BY return_status ORDER BY return_records DESC;
