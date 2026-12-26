# BharatCart — Indian E-commerce Customer Segmentation & Sales Optimization

An end-to-end portfolio case study built from a **synthetic** Indian marketplace dataset: 100,000 order records, 25,000 registered customers, 9 relational tables, 659,318 business rows, 2023–2025. This is not data from a real company.

**Author:** Nenavath Chandu | **Stack:** MySQL 8, Python, SQL, Power BI (PBIP source draft), GitHub Actions, HTML/CSS/JavaScript.

> Open [interactive dashboard](docs/index.html) after cloning, or publish GitHub Pages (instructions below). See [business decision memo](reports/BUSINESS_ANALYSIS.md) for results, statistics and proposed experiments. The live URL will appear in Settings → Pages after deployment.

![Executive analysis snapshot](docs/assets/executive_snapshot.png)

## Business outcomes from the simulation

| Finding | Interpretation |
|---|---|
| ₹198.49 Cr delivered item sales, ₹15.86 Cr gross item profit | 7.99% weighted margin; do not confuse with net collections |
| 66.54% sales from Electronics & Appliances | Large sales concentration in low-margin categories |
| 1,924 Champions contribute 22.75% delivered item sales | 8.81% of delivered purchasers; prioritize targeted retention |
| 4,470 At Risk customers contributed 30.44% historical sales | Validate win-back economics with a holdout |
| 42.87% of completed shipments late | Investigate promised SLAs and high-volume warehouses |
| Deep-discount (>20%) group margin −10.30% | Test SKU profitability guardrails |
| Delayed orders have ~0.57-star lower verified order-level mean rating | Association, not causal; synthetic data |

## Architecture

Raw CSV → Python ingestion → MySQL staging → validated relational tables → reusable SQL analytical views / 28 queries → Python stats + exports → Power BI report and public dashboard.

[Architecture and ERD](documentation/ARCHITECTURE.md) · [KPI dictionary](documentation/METRIC_DICTIONARY.md) · [Interview guide](documentation/INTERVIEW_GUIDE.md)

## Repository layout

| Folder | What to inspect |
|---|---|
| sql/ | DDL, staging, profiling, transformations, validation, views, optimization |
| sql/analysis/ | 28 individual business analyses: KPIs, trends, Pareto, RFM, cohort, basket, returns, fees, marketing and statistics |
| src/ | Parameterized DB ingestion, transaction orchestration, SQL export, statistical analysis, PBIP generator, independent SQLite reference harness |
| docs/ | Six-tab web dashboard + public aggregate CSV/JSON/JS snapshots |
| powerbi/ | Five-page PBIP draft, model, DAX, M, theme, build/publish guide; native validation required |
| reports/ | Management decision memo, recommendations, statistics and data limitations |
| documentation/ | Architecture, metric contract, source dictionary, interview prep, publishing and automation |
| tests/ | Snapshot reconciliation, model structure, dashboard logic, independent tiny fixture |
| .github/workflows/ | MySQL integration smoke test on CI; GitHub Pages deployment |
| data/raw/ | Local source CSVs (ignored by Git). Original archive not redistributed. |

## Run locally

See [automation guide](documentation/AUTOMATION.md). Python 3.10+, MySQL 8.0.16+; Power BI Desktop optional for native report. **Existing learning DB ecommerce_sales remains untouched.** The automation uses isolated ecommerce_sales_portfolio by default.

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
notepad .env
.\.venv\Scripts\python.exe -m src.pipeline --source "data/raw"
.\.venv\Scripts\python.exe -m src.build_powerbi
.\.venv\Scripts\python.exe -m unittest discover -s tests
```

Place original nine CSVs under data/raw or pass original ZIP path directly. Run ingestion once; explicit --replace refreshes the dedicated schema, not ecommerce_sales. Raw CSVs are immutable. The committed snapshot is already ready to display without installing MySQL. For a local refresh, use refresh.cmd; review then commit the aggregate output. See [automation guide](documentation/AUTOMATION.md).

## Power BI

Open powerbi/BharatCart/BharatCart.pbip in supported Power BI Desktop, refresh embedded aggregate model and validate each visual against SQL output. The source project is programmatically drafted, not Desktop-rendered. If PBIP is incompatible, use the included [manual build guide](powerbi/BUILD_GUIDE.md), CSVs, M and DAX. Power BI Desktop required for final PBIX save/publish.

## Publish and share

[GitHub publishing guide](documentation/GITHUB_PUBLISHING.md) provides the exact steps, including public URL and resume hyperlink. GitHub Actions publishes docs folder to Pages once enabled. GitHub Pages serves aggregate snapshot and does not access localhost MySQL.

## Verification

The full archive was loaded and checked using the included SQLite analytical reference harness; 28 analytical SELECTs ran, hard checks passed, source anomalies were documented, and Python snapshot checks plus JavaScript dashboard logic tests passed. A MySQL service workflow is included for native integration testing on GitHub. MySQL DDL and native Power BI project have not been executed/rendered here. Actual browser layout rendering was not possible; JS tab/filter logic was tested. No live GitHub deployment has been performed.

## Source and ethics

Source: Indian E-Commerce Customer & Order Intelligence Dataset (Synthetic), 2026, downloaded from Kaggle by the project author. Its source README states CC0 1.0. Actual dataset URL was not verified; verify and add it from Kaggle before publication. Data is fictional and not representative of the Indian market. The public package excludes raw transaction/customer files and credentials. No causal claims or realized ROI are made.
