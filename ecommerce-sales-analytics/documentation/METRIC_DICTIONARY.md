# KPI contract

Analysis scope: synthetic data, order placement dates 2023–2025; INR. Delivered-order status is our merchandising eligibility rule. RFM analysis cutoff = 2025-12-31. All order statuses are retained for operational analysis.

| Metric | Definition / grain | Guardrail |
|---|---|---|
| Total orders | COUNT(*) from orders | One row per order, includes failed/cancelled |
| Delivered merchandise sales | SUM(order_items.item_revenue) joined to delivered orders | Excludes tax and freight; reconciles subtotal |
| Delivered order value | SUM(orders.final_amount) delivered orders | Includes tax/freight; don't call net revenue |
| Gross item profit | SUM(item_revenue - item_cost) delivered lines | Not net profit; doesn't include fees/overhead |
| Weighted gross margin | Gross item profit / delivered merchandise sales | Never AVG(line margin %) |
| AOV | Delivered order value / delivered orders | Order-level numerator and denominator |
| Purchasers / repeat | Distinct customers with ≥1 / ≥2 delivered orders | Fixed observation window; not retention probability |
| RFM | Recency from cutoff to last delivered order; frequency distinct delivered orders; monetary subtotal of delivered orders | Don't use precomputed customer segment/status; deterministic NTILE recency & money, tie-aware fixed frequency buckets |
| RFM customer share | Segment count / all registered or delivered purchasers (explicit labels) | No-delivered segment excluded from purchaser share denominator |
| Monthly cohort | First delivered order month; active distinct cohort customers in each observed month divided by cohort size | Blanks = not yet observed; zero = observed no repeat purchases |
| Revenue concentration | Category merchandise sales / all delivered merchandise sales | One item belongs to one category; category order counts overlap |
| Gross collections | SUM(payments.amount_paid) | Includes collected orders later refunded |
| Net collections | Gross collections minus payment refunds | May include processing payments; before fees |
| Completed shipment delay | SUM(delayed_flag) / shipments with actual_delivery_date | Cancelled-in-transit excluded |
| Transit duration | DATEDIFF(actual_delivery_date, dispatch_date) | Use dates, not inconsistent recorded duration |
| Order-level return rate | Orders with status Returned / completed shipments | Different from item return request rate |
| Return request rate | Distinct order-product pairs with any return request / fulfilled order-product pairs | Not unit return rate, not refund completion rate |
| Mean review rating | Average order-level verified-review mean | Review selection bias; not average per line |
| Reported campaign ROAS | SUM(revenue_generated) / SUM(campaign_cost) | Reported attributed final order value, not net revenue/causal ROI |
| Basket lift A,B | Pair order share / (A order share × B order share) | Distinct order/category pairs, support threshold 50 |
| Quarter-end month share | Sales in Mar/Jun/Sep/Dec / quarterly sales | Not proof of quarter-end promotion effect; monthly length/seasonality/growth confound |

RFM segment rules in order of priority:
- Champions: R≥4, F≥4, M≥4.
- At Risk: R≤2, F≥3.
- Loyal: R≥3, F≥3 (after Champions).
- Promising: R≥4, F≤2.
- Hibernating: R≤2 (after At Risk).
- Developing: other purchasers; No delivered orders: non-purchasers under current rule.
- R and M use NTILE(5) with ID tie breaker; exact ties can cross boundaries. F uses thresholds 1, 2, 3–5, 6–9, ≥10 orders; all equal frequencies receive same score. Segment rules are analyst choices and should be validated against future behavior; they do not prove churn.

Source license note: synthetic dataset README states CC0. All financial values in reports are simulation output and should not be presented as real company results.
