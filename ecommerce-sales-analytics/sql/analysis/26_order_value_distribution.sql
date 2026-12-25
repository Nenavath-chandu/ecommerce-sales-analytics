-- Nearest-rank quartiles on delivered orders; population standard deviation.
WITH ranked AS (
 SELECT final_amount,ROW_NUMBER() OVER(ORDER BY final_amount,order_id) AS rn,COUNT(*) OVER() AS n
 FROM orders WHERE order_status='Delivered'
)
SELECT COUNT(*) AS observations,ROUND(AVG(final_amount),2) AS mean_aov,
 MIN(final_amount) AS min_aov,MAX(final_amount) AS max_aov,
 MIN(CASE WHEN rn>=0.25*n THEN final_amount END) AS p25_nearest_rank,
 MIN(CASE WHEN rn>=0.50*n THEN final_amount END) AS p50_nearest_rank,
 MIN(CASE WHEN rn>=0.75*n THEN final_amount END) AS p75_nearest_rank,
 MIN(CASE WHEN rn>=0.90*n THEN final_amount END) AS p90_nearest_rank,
 ROUND(SQRT(AVG(final_amount*final_amount)-AVG(final_amount)*AVG(final_amount)),2) AS population_sd
FROM ranked;
