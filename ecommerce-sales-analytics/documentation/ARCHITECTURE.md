# System architecture and why each tool exists

Business managers do not ask for SQL functions — they ask about revenue, retention, price, operations and marketing. The analyst translates those into definitions and metrics.

```mermaid
flowchart LR
  A[9 immutable CSVs] --> B[Python CSV ingestion & data contract]
  B --> C[MySQL raw staging]
  C --> D[Typed SQL tables + constraints]
  D --> E[SQL validation, reusable views & analytical marts]
  E --> F[Python aggregate export & statistical tests]
  F --> G[Power BI semantic model & report]
  F --> H[Static interactive web dashboard]
  H --> I[GitHub Pages]
  J[GitHub Actions] --> I
  J --> K[MySQL integration smoke test]
```

| Tool | Specific responsibility | When industry uses it |
|---|---|---|
| MySQL | Persist relational data; enforce keys and types; set-based joins, aggregations, CTEs, windows | Query operational DB/read replica for reporting; central warehouse may be larger scale |
| MySQL Workbench | Develop and inspect SQL; explain execution | Analysts debug queries interactively, then version them |
| Python | Ingest CSV via parameterized batches, validate headers/types, orchestrate transactions, export CSV/JSON, compute model-based statistics | Reproducible ETL/ELT, custom checks, scheduled jobs, APIs, analytics not easily expressed in SQL |
| Power Query / M | Import and shape BI-ready datasets, model source refresh | Connect BI to database or approved files; type data and shape reports |
| DAX | Filter-context-aware KPIs (weighted ratios, slicers) | Semantic model layer, not raw data cleaning |
| Power BI Desktop / Service | Visualize and distribute business insights | Desktop authors report; service hosts secure reports, refreshes with gateway if required |
| Excel (optional) | Small reconciliations, pivot tables, ad hoc business validation | Fast collaborative checks; not the main pipeline for 659k records |
| Git / GitHub | Version source, reviews, issue tracking, documentation | Collaboration, code review and reproducibility |
| GitHub Actions | Test fixture on real MySQL in CI, deploy static dashboard on push | Automated checks and deployment; not production data extraction |
| Windows Task Scheduler | Run local batch refresh with stored environment variables | For local workflows; a production scheduler might be Airflow/Dagster/managed orchestration |

Integration is purposeful: SQL owns business logic. Python calls SQL instead of reimplementing every metric in pandas. Power BI consumes the approved aggregates and handles the display/filter context. Public dashboard consumes only aggregate snapshots. Git tracks code and selected non-sensitive outputs; credentials and raw data stay local.

## Schema (operational / normalized data)

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    MARKETING_CAMPAIGNS o|--o{ ORDERS : attributes
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : describes
    ORDERS ||--|| PAYMENTS : pays
    ORDERS ||--o| SHIPMENTS : ships
    ORDERS ||--o{ RETURNS : requests
    PRODUCTS ||--o{ RETURNS : references
    CUSTOMERS ||--o{ RETURNS : requests
    ORDERS ||--o{ CUSTOMER_REVIEWS : receives
    CUSTOMERS ||--o{ CUSTOMER_REVIEWS : writes
    PRODUCTS ||--o{ CUSTOMER_REVIEWS : evaluates
```

Relationship claims refer to the supplied snapshot and target constraints. A payment and shipment record are unique by order_id; missing shipment is meaningful. Returns and reviews are linked by order/customer/product, not by a unique line item; never directly join both event tables to line items and sum money. Pre-aggregate at order or order-product grain first.

## Production considerations

The portfolio implements a full refresh on an isolated MySQL database for a fixed 2023–2025 source. It validates types and primary keys, uses foreign keys and CHECK constraints, checks financial identities and reconciles output totals. Advisory DB lock and explicit replace flag minimize accidental overlapping/deleting. Data writes are transactional; schema/VIEW DDL and final output file replacements are not one atomic transaction. In production use dedicated least-privilege accounts, managed secrets, immutable source buckets, versioned warehouse marts, audit tables, incremental CDC, controlled backfills, alerting, orchestration and deployment environments. Don't call this deployed at a real company.
