# dbt Treasury & Risk Mart

Treasury and risk data mart: consumes conformed tables from finance-foundation and builds treasury/risk analytics models.

Part of the [Consolidated dbt Docs](https://github.com/praveenvenugopalr/consolidated-dbt-docs) multi-project documentation pipeline.

## Models

```
models/treasury_risk/
  ├── dm_liquidity_position.sql  → Daily liquidity and available balance analysis
  ├── dm_interest_rate_risk.sql  → Interest rate exposure by account type
  └── dm_credit_exposure.sql     → Credit risk metrics and exposure summary
```

## Local Development

```bash
pip install dbt-duckdb duckdb
python3 scripts/seed_from_upstream.py   # Creates DuckDB views simulating upstream conformed tables
dbt run --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

No external database required — uses DuckDB locally with `scripts/seed_from_upstream.py` to simulate upstream dependencies.

## CI/CD

On push to `main`, GitHub Actions:
1. Seeds upstream conformed tables (via `seed_from_upstream.py`)
2. Builds the project and generates docs
3. Uploads `manifest.json` + `catalog.json` as artifacts
4. Triggers the consolidated-dbt-docs repo to rebuild the unified site

### Required Secret

| Secret | Purpose |
|--------|---------|
| `DOCS_DISPATCH_TOKEN` | PAT with `contents:read` + `actions:read` on the consolidated-dbt-docs repo |

See the [consolidated-dbt-docs README](https://github.com/praveenvenugopalr/consolidated-dbt-docs#quick-start-fork--configure) for full setup instructions.
