# How to run and automate the complete project on Windows

Your current learning database is ecommerce_sales. The packaged automation deliberately uses a **separate** ecommerce_sales_portfolio schema, so your previous work is not overwritten.

1. Start local MySQL Server 8.0.16+ (Workbench is only a client).
2. Open PowerShell in this repository. Ensure Python 3.10+ available and use:

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
notepad .env
```

Set MYSQL_USER and MYSQL_PASSWORD to your local credentials. Keep .env private. Use root only in local development; in production restrict privileges to this dedicated schema. The loader requires CREATE, INSERT, DELETE (only replace), SELECT, CREATE VIEW and REFERENCES privileges in the database. Do not export the password.

Either extract original nine CSVs to data/raw, or use original ZIP path directly:

```powershell
.\.venv\Scripts\python.exe -m src.pipeline --source "data/raw"
# OR
.\.venv\Scripts\python.exe -m src.pipeline --source "C:/Users/YourName/Downloads/indian-ecommers.zip"
.\.venv\Scripts\python.exe -m src.build_powerbi
.\.venv\Scripts\python.exe -m unittest discover -s tests
```

Do not run both ingestion commands. First run refuses if target/staging already contains data; use --replace explicitly for refresh of default dedicated schema. For existing fully loaded portfolio DB use --export-only, which assumes the analytical views already exist. For your earlier ecommerce_sales database (possibly missing tables or campaign FK), prefer dedicated rebuild rather than overwrite. After export, inspect docs/data/quality.json and snapshot.json. In Workbench connect to local database and USE ecommerce_sales_portfolio to inspect.

## How Python connects

pymysql.connect(host=..., port=..., user=..., password=..., charset="utf8mb4") creates a DB connection. cursor.execute runs SQL; executemany inserts batches using parameterized statements (safe for quoted text); commit makes transactions durable; rollback reverses transaction writes if validation fails. The script loads raw staging records and invokes versioned SQL files. The standalone SQLite reference harness is optional and used to validate portable analytical SELECTs, not a substitute for native MySQL execution.

## Schedule a local refresh

Use Task Scheduler → Create Task.
- Trigger: daily/weekly only if you have new data; historical dataset doesn't require daily refresh.
- Action: Start a program, program/script: cmd.exe; arguments: /c "C:\path\ecommerce-sales-analytics\refresh.cmd". Start in: C:\path\ecommerce-sales-analytics
- Run only when appropriate; MySQL server must be running and data/raw populated.
- Run manually once and check Last Run Result and task history. Refresh script exits nonzero on failure. No auto-push; review validated output then git commit/push.

This is a fixed historical full-refresh project, not an incremental live production workload. To handle new years update RFM cutoff and cohort date horizon deliberately, add a calendar spine and change data contracts; don't simply append future records.

## CI/CD

.github/workflows/ci.yml tests committed snapshot, smoke-tests dashboard JS, generates independent tiny fixture in runner and runs load/reload against a MySQL 8 service. This workflow is intended to confirm MySQL compatibility after publishing; it was not run in GitHub here. Pages workflow publishes docs on main push. For private business data do not deploy aggregate data unless approved.
