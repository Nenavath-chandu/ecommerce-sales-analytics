# Native Power BI report — setup and fallback

This folder includes a generated **PBIP source project draft** (BharatCart/BharatCart.pbip), embedded aggregate-only semantic model and five designed report pages. It has not been opened or rendered in Power BI Desktop in this environment. It is not a tested PBIX file. The included web dashboard is the public recruiter-friendly alternative.

## Open, validate and save

1. Install current Power BI Desktop for Windows. If your version requires preview options, enable Power BI project and enhanced report format. Extract the entire repository (keep the PBIP, Report and SemanticModel folders together).
2. Open powerbi/BharatCart/BharatCart.pbip. If prompted to convert project format, keep a backup. Refresh to materialize embedded Power Query tables; no credentials or absolute CSV paths are needed.
3. Check executive page against docs/data/01_executive_kpis.csv: ₹198.49 crore delivered item sales; ₹15.86 crore gross item profit; 80,679 delivered orders; AOV ₹25,834.60.
4. Select 2025 using Year slicer: item sales should be approximately ₹90.18 crore. Other pages are full-history snapshots, not year-filtered.
5. View → Themes → Browse for themes → theme.json. Set card display units to None (Cr measures already divide by crore). Ensure line charts sort by month ascending and bars by selected metric. Add conditional background colours to cohort Retention matrix. Verify each page and save a PBIX locally if desired; keep PBIP source in Git.
6. If Desktop rejects any draft PBIR/model format, use the fallback below rather than treating the JSON as a PBIX.

## Fallback: build the native report from included aggregate CSVs

Home → Get data → Text/CSV; load files under docs/data and rename as below. Set types correctly. Dates may be types date or ISO text; IDs and labels as text; counts whole numbers; amounts decimal/currency. Percent columns are non-additive, so use DAX measures instead of summing them. The reusable function is in power_query.m.

| CSV prefix | Model table |
|---|---|
| 01 | KPI |
| 02 | Monthly |
| 03 | Category |
| 04 | CategoryYear |
| 06 | RFM |
| 07 | Cohort |
| 09 | Discounts |
| 10 | Payments |
| 11 | Warehouses |
| 12 | Shipping |
| 13 | ReturnReasons |
| 14 | ReturnsByCategory |
| 15 | Reviews |
| 16 | DeliveryReturns |
| 17 | Marketing |
| 22 | Acquisition |
| 24 | Yearly |

Add a calculated column in Monthly: year = YEAR(Monthly[month_start]) if date; or VALUE(LEFT(Monthly[month_start],4)) if ISO text. Create a new table Year = DISTINCT(Yearly[year]); connect Year[year] 1→* to Monthly[year], CategoryYear[year] and Yearly[year], single direction. Other aggregate tables are disconnected intentionally because they represent different grains and scopes; use page-specific filters. Add measures.dax expressions **one at a time** to the indicated table.

| Page | Visuals and fields |
|---|---|
| Executive | Year slicer (Year[year]); cards (Monthly Item Sales Cr, Gross Profit Cr, Delivered Orders, AOV); monthly sales line; category sales bar; monthly Gross Margin line |
| Customers | KPI Purchasers, Repeat Rate; RFM segment bars (Segment Customers, Segment Sales Cr); cohort matrix: rows cohort_month, columns month_number, values Retention; apply conditional formatting |
| Products | Category category → Profit Cr and Margin; Discounts discount_band → Band Margin; ReturnsByCategory category → Return Request Rate |
| Operations | KPI Collections Cr, Refunds Cr, Delay Rate; warehouse_city → Warehouse Delay Rate; payment_method → Payment Net Cr; return_reason → Return Requests; delivery_group → Mean Rating |
| Marketing | Marketing channel → ROAS and Spend Cr; Acquisition acquisition_channel → Acquired Purchasers and Acquisition Repeat Rate |

Use a 1280×720 canvas, the theme file, readable chart titles and units. Don't use customer-level fields in the public report.

## Industry alternative: connect to MySQL directly

Install Oracle MySQL Connector/NET, then Get Data → MySQL database; use localhost:3306 and ecommerce_sales_portfolio (or your verified existing ecommerce_sales schema). Use database-reader credentials; select views or enter native SQL under advanced options.

For confidential transactional drilldown, prepare two facts: v_order (one row/order) and v_delivered_item (one row/item). Dimension tables Date, Customer, Product hold unique keys with 1:* single-direction links to appropriate facts. Never join facts directly in a manner that duplicates amounts. Product filters do not automatically allocate order-level shipping/tax to categories. Use measures like SUM(v_delivered_item[item_revenue]), DISTINCTCOUNT(v_delivered_item[order_id]) and DIVIDE(SUM(v_delivered_item[profit]),SUM(v_delivered_item[item_revenue])). Cash collections stay at payment/order grain.

## Refresh and publish

- After a successful Python/MySQL refresh, run python -m src.build_powerbi from repository root to regenerate the embedded snapshot PBIP. Reopen Desktop, refresh, verify and save. This generator overwrites its generated pages; use --out for a separate generated copy if you have manually edited visuals. A CSV-imported PBIX can instead refresh its CSV inputs.
- Publish to Power BI Service if your account supports it. A normal sharing link may require recruiter sign-in. Publish to web can provide a no-login link only if authorized by your tenant and supported by the model. It exposes underlying model data publicly. Use it ONLY for aggregate synthetic data. DirectQuery, RLS and some connection types are unsupported for public embedding.
- Scheduled Power BI Service refresh of a local MySQL database needs a suitable gateway and credentials. GitHub Pages serves the aggregate historical snapshot with no gateway or database exposure. It updates when you push regenerated snapshot files to main.

Official docs:
- https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-report
- https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-dataset
- https://learn.microsoft.com/en-us/power-query/connectors/mysql-database
- https://learn.microsoft.com/en-us/power-bi/collaborate-share/service-publish-to-web/
