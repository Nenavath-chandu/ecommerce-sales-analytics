# BharatCart: customer segmentation & profitable sales growth

**Decision memo | Analysis cutoff 31 December 2025 | INR | Synthetic marketplace simulation**

Prepared as a portfolio case study for Nenavath Chandu. All results below are calculated from the uploaded dataset, not from a real company. No implementation or realized business uplift is claimed.

## Executive summary

The marketplace's delivered merchandise sales reached ₹198.49 crore on 80,679 delivered orders. Gross item profit was ₹15.86 crore, a weighted margin of 7.99%. 21,849 of 25,000 registered customers had delivered purchases, and 78.25% of those purchasers had at least two delivered orders. Sales are heavily concentrated in Electronics and Appliances. Strong 2025 growth contrasts with low margins in these categories and losses on deeply discounted lines. The proposed business strategy is to prioritize margin discipline and customer retention rather than maximizing order volume.

| KPI | Result | Definition |
|---|---:|---|
| Orders recorded | 100,000 | All statuses |
| Delivered orders | 80,679 | Delivered only |
| Delivered item sales | ₹198.49 Cr | Merchandise subtotal, after item discounts |
| Delivered order value | ₹208.43 Cr | Final billed amount including taxes/freight |
| AOV | ₹25,834.60 | Delivered order value / delivered orders |
| Gross item profit | ₹15.86 Cr | Item sales minus item cost |
| Gross item margin | 7.99% | Gross profit / item sales |
| Units delivered | 472,749 | SUM(quantity) on delivered orders |
| Purchasing customers | 21,849 | At least 1 delivered order |
| Repeat customers | 17,096 (78.25%) | At least 2 delivered orders |
| Net collections | ₹212.23 Cr | Payment amount less refunds; includes processing |
| Late completed shipments | 37,448 / 87,360 (42.87%) | Promised delivery date missed |

## 1. Sales growth and seasonality

| Year | Delivered orders | Delivered item sales |
|---|---:|---:|
| 2023 | 21,984 | ₹54.68 Cr |
| 2024 | 22,057 | ₹53.63 Cr |
| 2025 | 36,638 | ₹90.18 Cr |

2025 sales increased by approximately **68.16%** versus 2024. December 2025 was the highest observed month (₹15.99 Cr item sales, 6,445 delivered orders). Quarter-ending months (March, June, September, December) contribute **35.87%** of overall delivered item sales, and exceed one-third of their quarter's sales in 7 of 12 quarters. This is some evidence of concentration in quarter-end months, not a universal quarter-end surge. Compare per-day demand, festival timing, acquisition, promotion intensity and category mix before attributing the result.

SQL: 02_monthly_sales, 19_quarterly_sales, 24_yearly_sales. Recommendation: use calendar-aware comparisons and separate order volume from AOV.

## 2. Category concentration does not equal profitability

| Category | Item sales | Sales share | Weighted margin |
|---|---:|---:|---:|
| Electronics | ₹99.43 Cr | 50.09% | 0.60% |
| Appliances | ₹32.64 Cr | 16.45% | 3.88% |
| Home & Kitchen | ₹12.79 Cr | 6.44% | 17.99% |
| Furniture | ₹12.05 Cr | 6.07% | 9.71% |

Electronics + Appliances generate **66.54%** of delivered item sales, but have low gross item margins. Home & Kitchen contributes about ₹2.30 Cr gross item profit, exceeding Electronics' ₹0.60 Cr despite much lower sales. A blanket expansion of the highest revenue categories could destroy contribution profit if discounts or fulfilment costs are not controlled.

Discount bands: 0% discounts yield 19.83% weighted margin; >0–10% yields 15.39%; >10–20% yields 4.10%; >20% yields **−10.30%** (about −₹4.61 Cr gross item profit). Product mix and different demand conditions confound comparisons.

**Action:** Pricing team should test SKU-level discount ceilings and contribution-aware promotions, with guardrails for conversion and retention. If margin improved 1 percentage point at unchanged merchandise sales, the arithmetic opportunity would be ₹1.98 Cr gross item profit; this is a scenario, not a forecast.

SQL: 03_category_sales, 08_product_performance, 09_discount_analysis, 23_loss_making_categories.

## 3. Customer RFM and retention

RFM derived independently from delivered transactions. Recency cutoff 31 Dec 2025; Frequency = delivered order count; Monetary = delivered merchandise subtotal. Recency and monetary use NTILE(5), frequency uses business thresholds; segment rules are documented in METRIC_DICTIONARY.md.

| Segment | Customers | Share of 21,849 purchasing customers | Delivered sales share | Recommended hypothesis |
|---|---:|---:|---:|---|
| Champions | 1,924 | 8.81% | 22.75% | Test VIP experience and complementary offers |
| Loyal | 5,957 | 27.26% | 31.27% | Explore repeat basket opportunities |
| At Risk | 4,470 | 20.46% | 30.44% | Test win-back campaigns against a holdout |
| Hibernating | 4,270 | 19.54% | 6.83% | Low-cost reactivation only if profitable |

Other segments and no-delivered customers are in the RFM export. Champions are 7.70% of all registered customers (not 18%). At Risk customers contributed ₹60.43 Cr historical item sales; their historical spending is not guaranteed future spending. Their mean recency is 717.2 days, indicating substantial inactivity under our chosen RFM rules. Do not call inactive customers proven churners.

**Retention approach:** Use cohort of first delivered order; compare same age of cohort to avoid recency bias. For example January 2023 cohort has 214 purchasers, 119 active in month 1 (55.61%), 99 in month 2 (46.26%). Cohort retention is periodic activity, not cumulative survival. A person can reappear in a later month. Blanks in the matrix are unobserved periods.

**Cross-sell:** Automotive Accessories + Stationery has 128 co-occurring delivered orders, lift 1.203 and support only 0.16%. This is weak, low-support evidence for a possible test, not a strong association to deploy automatically. Use random holdouts and track incremental margin.

SQL: 06_rfm_segments, 07_cohort_retention, 18_market_basket, 21_customer_repeat_year, 27_purchase_intervals.

## 4. Payments, refunds and operational performance

₹239.10 Cr originally collected; ₹26.87 Cr payment refunds; ₹212.23 Cr net collections; ₹0.80 Cr fees. Cash collection is not recognized revenue and gross item profit is not net income. In this dataset all delivered orders have Success payment status; processing orders also include successful payments.

**Refund reconciliation caveat:** there are completed item-refund events without matching payment refunds, as well as return events recorded against cancelled/failed/processing orders. The two tables do not represent the same accounting scope. Payment refunds are used for collection KPIs; item return reasons and completed refund amounts are shown separately. Escalate reconciliation to the data owner instead of subtracting both amounts or presenting a net revenue claim.

Delivery: 42.87% of completed shipments are late. Kolkata has the highest delay rate (43.64%) but Delhi-NCR (Gurugram) has the largest late volume (9,691), making it a potential focus for volume reduction. Rates are close; investigate promised service, order mix and capacity before assigning responsibility. A 5-percentage-point improvement at 87,360 completed shipments would mean ~4,368 fewer late deliveries, if shipment volume is unchanged.

SQL: 10_payment_methods, 11_warehouse_performance, 12_shipping_methods, 13_return_reasons, 14_category_return_rate, 28_refund_reconciliation.

## 5. Statistical reasoning

### Descriptive distribution

Delivered final order amounts (n=80,679): mean ₹25,834.60, nearest-rank median ₹9,525.60, Q1 ₹3,625.86, Q3 ₹25,791.26, P90 ₹65,846.24, population SD ₹45,163.27. Mean far exceeds median: high-value orders pull up the average. Report median and percentiles alongside AOV. The high amounts are not automatically invalid outliers. SQL: 26_order_value_distribution.

### Is lateness associated with returns?

| Group | Completed | Returned | Return rate |
|---|---:|---:|---:|
| Delayed | 37,448 | 2,897 | 7.74% |
| On time | 49,912 | 3,784 | 7.58% |

Difference = +0.155 percentage points; approximate 95% CI −0.202 to +0.511 pp; two-sided two-proportion z-test p≈0.394. The interval includes zero and the observed effect is small. Do not claim a meaningful or causal return uplift from lateness.

### Is lateness associated with ratings?

Use one mean verified review per order, not a raw review join. Delayed reviewed orders: 22,784; mean 3.367 stars. On-time: 30,544; mean 3.933. Difference −0.566 stars (approximate independent-sample 95% CI −0.579 to −0.552). This is a more substantial descriptive association than return rate, but selection into reviews, repeat customers and generated data mean inferred precision is illustrative. No real-market inference or causal conclusion.

A credible next step with real data: stratify on shipping method/region, cluster by customer where appropriate, predefine outcomes, randomize an operational intervention, and measure delivery reliability and subsequent customer experience. In a simulated dataset, these exercises demonstrate technique only.

SQL: 15_review_performance, 16_delivery_returns. Python: src/common.py statistical_summary; the actual exact calculations are saved in docs/data/statistics.json.

## 6. Marketing

Highest reported ROAS channels include Direct/App (6.195x), Organic Search (5.309x) and Referral (5.093x). Recorded campaign value is attributed final order value, not incremental delivered profit. Costs and funnel metrics were generated, and there is no randomized exposure or untreated control. The marketer should test reallocations in small controlled experiments and compare incremental gross profit after campaign cost, with conversion and refund guardrails. SQL: 17_marketing_channel, 22_customer_acquisition.

## 7. Priority action plan

| Priority / owner | Decision | Success metric | Guardrail |
|---|---|---|---|
| P1 Pricing | Test deep-discount caps, contribution-aware SKU targeting | Incremental gross item profit per eligible order | Conversion, repeat rate, returns |
| P1 CRM | Champions loyalty + At Risk holdout campaign | Incremental profit/customer and 30/60-day repeat | Unsubscribe, incentive cost |
| P1 Operations | Pilot improved SLA capacity in highest late-volume warehouse | Late delivery rate + count | Transit cost, cancellations |
| P2 Product | Improve fit/size descriptions and return-prone products | Order-product request rate | Conversion and margin |
| P2 Marketing | A/B test channel spend shifts | Incremental contribution per rupee | Attributed-vs-incremental gap |

## 8. Quality & limitations

All 11 hard financial/relationship checks in the reference harness pass. Warnings are preserved: 910 recorded shipment durations differ from date-calculated values; 409 return events belong to non-fulfilled order statuses; 1,913 completed item-return events lack payment refunds; 99,512 order lines precede the product catalogue's recorded launch date. These source inconsistencies are not silently cleaned or invented away. Launch-date analysis is excluded. Return/refund metrics are clearly separated by grain and status. Source receipt dates and product-launch logic need data-owner clarification before production use.

Analytical SQL queries were executed against the full uploaded archive through a SQLite compatibility harness (MySQL date adapters; floating decimal storage). Exact MySQL DECIMAL transformation, native MySQL runtime and source-controlled report rendering must be verified locally/CI. No production performance claims or measured intervention uplifts are made. Report numbers are rounded and may be slightly different due to decimal arithmetic/display. Aggregate snapshot and SQL are included.
