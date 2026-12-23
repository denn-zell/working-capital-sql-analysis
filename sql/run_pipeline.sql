-- Runs the whole pipeline in order. Start DuckDB in the repository root:
--   duckdb working_capital.duckdb
--   .read sql/run_pipeline.sql
-- .bail on stops at the first error, so later steps never run on broken data.
-- The export runs after the tests, so output/ is only updated when all tests pass.

.bail on

.read sql/01_raw/01_load_raw.sql
.read sql/01_raw/02_load_seeds.sql

.read sql/02_staging/01_stg_filings.sql
.read sql/02_staging/02_stg_financial_values.sql

.read sql/03_intermediate/01_int_line_items.sql
.read sql/03_intermediate/02_int_annual_financials.sql
.read sql/03_intermediate/03_int_restated_values.sql

.read sql/04_marts/01_working_capital_kpis.sql

.read sql/05_analysis/01_industry_benchmarks.sql
.read sql/05_analysis/02_ccc_trend.sql
.read sql/05_analysis/03_ccc_drivers.sql
.read sql/05_analysis/04_cash_release_scenario.sql

.read sql/06_tests/01_data_tests.sql
.read sql/06_tests/02_filing_reconciliation.sql

.read sql/07_export/01_export_outputs.sql
