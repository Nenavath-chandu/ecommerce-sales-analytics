# GitHub publishing: exact Windows steps

## 1. Prepare locally

Extract ecommerce-sales-analytics into a folder. Run the dashboard by opening docs/index.html in a browser. Confirm the README and reports display. Open and validate PBIP in Power BI Desktop separately.

Install Git for Windows from https://git-scm.com/download/win. Open Git Bash or VS Code terminal in the project root. Configure your Git name and email if prompted.

## 2. Create repository

Sign in to GitHub, choose New repository, name it ecommerce-sales-analytics, choose **Public** only if you want recruiters to have access. Do not initialize README since included. Open the terminal in your extracted project.

```bash
git init -b main
git add .
git status
git commit -m "Build Indian ecommerce SQL analytics portfolio"
git remote add origin https://github.com/YOUR_USERNAME/ecommerce-sales-analytics.git
git push -u origin main
```

Replace YOUR_USERNAME with your actual username. GitHub may ask you to authenticate through Git Credential Manager. Do not enter passwords or tokens in code or commit them. Check your staging status before commit. If remote already has files, clone it first and copy this package into clone; don't force push.

### Publish public dashboard

1. Repo → Settings → Pages.
2. Build and deployment → Source → **GitHub Actions** (this package includes a Pages workflow).
3. Actions → Publish aggregate dashboard → Run workflow → main. Wait for deployment to succeed.
4. Settings → Pages shows the actual website address. Usually https://YOUR_USERNAME.github.io/ecommerce-sales-analytics/
5. Open it in a private/incognito browser and inspect all six tabs. This tests public access without your GitHub session.
6. Actions → Data and SQL checks should run real MySQL smoke test against the independent fixture and snapshot tests. It does not send your raw files to GitHub. If checks fail, inspect logs and fix before advertising the repo.

No GitHub repository or public URL has been created by the assistant. The URLs above are templates until you publish.

Alternative without Pages workflow: Settings → Pages → Deploy from a branch → main → /docs → Save. Choose either Pages source, not both.

## 3. What to upload

Commit: README.md; requirements.txt; .env.example; .gitignore; src/; sql/; tests/; documentation/; reports/; powerbi/ source files; docs/ (including aggregate CSV, JS and HTML); refresh.cmd; .github/workflows/. Source aggregate data is synthetic and has no individual customer IDs. Verify original dataset license/terms before publishing source; this package avoids source redistribution.

Never upload: real .env file; passwords, keys or tokens; raw customer data; cleaned row-level CSVs and DB dumps; venv; .pbi cache; private PBIX; archives or logs. Review git status, and use git diff --cached --stat. If a credential was committed previously, remove it from exposure and rotate it; .gitignore alone doesn't erase Git history.

## 4. Make links live on resume

After successful deployment, add these hyperlinks to your project title or separate labels:
- Code: https://github.com/YOUR_USERNAME/ecommerce-sales-analytics
- Live dashboard: https://YOUR_USERNAME.github.io/ecommerce-sales-analytics/
- Power BI public report (optional): actual service-generated link only after publishing and verifying tenant permissions. Otherwise link the PBIP source folder in the repo.

In Word, select text → Ctrl+K → paste the exact URL. Export PDF and click each link to confirm it opens in a signed-out browser. The public dashboard is an interactive *historical snapshot*, not a live connection to MySQL.

## 5. Refresh

Run refresh.cmd locally after placing files in data/raw. This refreshes the dedicated DB and aggregate exports, rebuilds the generated Power BI source, and runs tests. Review diffs and output QA, then:

```bash
git add docs/data powerbi
git commit -m "Refresh validated analytics snapshot"
git push
```

The Pages workflow deploys when docs changes. The project does not auto-push credentials or raw data. GitHub Actions performs smoke testing of the pipeline, not the full private local dataset. GitHub-hosted runners cannot reach your localhost MySQL; production-grade online refresh requires managed infrastructure and secrets.

Official reference: https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site
