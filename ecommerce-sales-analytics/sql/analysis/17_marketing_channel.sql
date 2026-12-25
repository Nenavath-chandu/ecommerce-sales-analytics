-- Use campaign-level sums: recorded revenue may include non-delivered orders.
SELECT channel,COUNT(*) AS campaigns,SUM(impressions) AS impressions,SUM(clicks) AS clicks,
 SUM(conversions) AS attributed_orders,SUM(campaign_cost) AS campaign_cost,SUM(revenue_generated) AS attributed_order_value,
 ROUND(SUM(revenue_generated)/NULLIF(SUM(campaign_cost),0),3) AS reported_roas,
 ROUND(SUM(campaign_cost)/NULLIF(SUM(conversions),0),2) AS cost_per_attributed_order
FROM marketing_campaigns GROUP BY channel ORDER BY reported_roas DESC;
