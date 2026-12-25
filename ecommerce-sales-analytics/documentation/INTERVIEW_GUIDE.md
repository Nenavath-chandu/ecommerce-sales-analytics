# Defend the project in a technical/business interview

## 90-second explanation

I developed a simulated Indian marketplace analytics system on 100,000 orders and nine interconnected CSVs. The objective was to prioritize profitable sales growth and retention. I designed a staged MySQL schema, validated primary/foreign keys, preserved missing values and reconciled line-level sales with order totals. SQL CTEs and window functions calculate sales trends, contribution, RFM, cohorts and basket associations. Python automates ingestion, quality checks, statistics and aggregate exports. A Power BI-oriented semantic model and web dashboard translate these into operational decisions. The data is synthetic, so I report descriptive insights and suggested experiments, not realized business outcomes.

## Questions you must be able to answer

1. Why stage all source data as text? (Preserve original inputs; parse types after profiling; constraints on final tables.)
2. Why use DECIMAL for money? (Exact decimal arithmetic rather than binary approximate representation.)
3. How prevent duplicates? (Required primary keys, distinct checks before load, unique payments/shipments order ID, foreign keys.)
4. Why not sum final_amount after joining order_items? (One-to-many fanout; aggregate on order grain.)
5. Why use COUNT(DISTINCT order_id) per category? (A single order may have multiple item rows; category order counts still overlap.)
6. Why does an anti-join check right-side primary key IS NULL? (LEFT JOIN preserves the left row; unmatched right fields NULL.)
7. Why do you use CTEs? (Break business logic into inspectable steps; named single-query result.)
8. GROUP BY vs window function? (Grouping collapses rows; windows compute across a partition while retaining rows.)
9. How is recency scored? (Older recency ordered DESC so highest tile is most recent; monetary ascending; deterministic tie breaker; frequency fixed thresholds.)
10. Why not use existing customer_segment? (Precomputed latent simulation feature may encode outcomes; rederive from delivered transactions.)
11. Why use weighted margin? (Ratio of total profit to total merchandise sales, not average of unequal-value lines.)
12. Why separate collections from sales? (Refunds, processing payments, tax/freight, recognition and fees differ.)
13. What is cohort retention? (First delivery month cohort; same cohort base per month; observed months only.)
14. What is correlation versus causation? (Delayed review ratings are lower, but assignment/selection/confounding precludes causal conclusion.)
15. What would you measure in A/B test? (Incremental contribution profit per eligible customer; guardrails: delivery delay, refunds, margin.)
16. What changed when you added a database index? (Explain range/index predicate design and use EXPLAIN ANALYZE; don't claim speedup until measured.)
17. How does automation work? (Batch CSV → stage → validate keys/types → typed inserts → SQL business tests → export; run fixture in CI.)
18. Why Python plus SQL plus Power BI? (SQL owns logic; Python orchestrates and computes statistical summarization; BI renders filter-context metrics.)
19. What would you change in production? (Incremental ingestion, CDC, role access, secrets, monitoring and controls, versioned artifacts.)
20. Why synthetic data? (Public portfolio privacy, repeatability, known generated patterns; findings are not real-market evidence.)

## Practice tasks

- Rebuild on your local MySQL instance and inspect staging, schema and QA output.
- Independently reproduce the 66.54% combined category share without reading the answer.
- Rewrite category contribution using a CTE and window SUM. Check its denominator.
- Explain the RFM CASE ordering and adjust one threshold, compare segment sizes, then revert.
- Compare a frequency-only repeat definition with delivered orders, and explain the difference.
- Open and validate Power BI, take an original screenshot from your own execution; walk through all five pages.
- Run EXPLAIN ANALYZE on the query in sql/18_query_optimization.sql; record measured results, not guesses.
- For your resume, mention only results/skills you can personally explain and that you ran successfully.

## Suggested resume wording after local verification

**Indian E-commerce Customer Segmentation & Sales Optimization | MySQL, Python, Power BI**
- Built a reproducible analytics pipeline for 100K synthetic orders across nine relational datasets; implemented staged ingestion, constraints and financial consistency checks.
- Used SQL CTEs, joins and window functions to measure ₹198.49 Cr delivered merchandise sales, identify 66.54% concentration in Electronics & Appliances, and segment customers using RFM.
- Automated SQL exports and business reporting with Python; analyzed cohort retention, weighted margins, payment reconciliation and delivery performance; developed a Power BI report and public dashboard.

The last bullet is appropriate after personally validating the native Power BI report and deploying the dashboard. Do not claim a real company engagement or actual business improvement.
