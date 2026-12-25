SELECT category,COUNT(*) AS delivered_lines,SUM(CASE WHEN profit<0 THEN 1 ELSE 0 END) AS loss_making_lines,
 SUM(CASE WHEN profit<0 THEN profit ELSE 0 END) AS negative_line_profit,SUM(profit) AS gross_profit
FROM v_delivered_item GROUP BY category ORDER BY negative_line_profit;
