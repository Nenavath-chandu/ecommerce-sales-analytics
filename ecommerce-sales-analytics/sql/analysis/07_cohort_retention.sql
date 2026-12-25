-- First delivered purchase cohort; all mature month cells, including zero activity.
WITH activity AS (
 SELECT DISTINCT customer_id,DATE_FORMAT(order_date,'%Y-%m-01') AS activity_month
 FROM orders WHERE order_status='Delivered'
), firsts AS (
 SELECT customer_id,MIN(activity_month) AS cohort_month FROM activity GROUP BY customer_id
), sizes AS (
 SELECT cohort_month,COUNT(*) AS cohort_size FROM firsts GROUP BY cohort_month
), months AS (
 SELECT DISTINCT DATE_FORMAT(order_date,'%Y-%m-01') AS activity_month FROM orders
), observed AS (
 SELECT f.cohort_month,a.activity_month,COUNT(*) AS active_customers
 FROM activity a JOIN firsts f ON a.customer_id=f.customer_id GROUP BY f.cohort_month,a.activity_month
)
SELECT s.cohort_month,m.activity_month,
 (YEAR(m.activity_month)-YEAR(s.cohort_month))*12+MONTH(m.activity_month)-MONTH(s.cohort_month) AS month_number,
 s.cohort_size,COALESCE(o.active_customers,0) AS active_customers,
 ROUND(100.0*COALESCE(o.active_customers,0)/NULLIF(s.cohort_size,0),2) AS retention_pct
FROM sizes s CROSS JOIN months m LEFT JOIN observed o ON s.cohort_month=o.cohort_month AND m.activity_month=o.activity_month
WHERE m.activity_month>=s.cohort_month AND m.activity_month<='2025-12-01'
ORDER BY s.cohort_month,month_number;
