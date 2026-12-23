# Data Dictionary

The pipeline builds its tables in layers, each in its own schema:
`raw` → `staging` → `intermediate` → `marts` → `analysis`. Reference data is kept
in `seeds`, test results in `tests`.

## raw

Unchanged copies of the SEC files; all columns are text. The SEC data set
description documents every field.

| Table | Grain | Source |
|---|---|---|
| `raw.sub` | One row per filing | `data/raw/*/sub.txt` |
| `raw.num` | One row per reported value | `data/raw/*/num.txt` |

Both tables have an additional column `filename` with the source file.

## seeds

### seeds.companies

One row per company in the analysis.

| Column | Type | Description |
|---|---|---|
| `cik` | INTEGER | SEC Central Index Key, the permanent company ID |
| `ticker` | VARCHAR | Stock ticker |
| `company_name` | VARCHAR | Company name used in the outputs |
| `industry` | VARCHAR | Industry used for peer comparisons |

### seeds.tag_mapping

One row per XBRL tag that is used for a line item.

| Column | Type | Description |
|---|---|---|
| `line_item` | VARCHAR | `inventory`, `receivables`, `payables`, `revenue` or `cost_of_sales` |
| `tag` | VARCHAR | XBRL tag in the SEC data |
| `duration_quarters` | INTEGER | 0 for balance sheet values, 4 for annual values |
| `priority` | INTEGER | Used if a company reports several tags for one line item; the lowest number wins |

### seeds.excluded_values

One row per value in the SEC data that is known to be wrong (see methodology).

| Column | Type | Description |
|---|---|---|
| `adsh` | VARCHAR | Filing that contains the value |
| `ticker` | VARCHAR | Company, only for readability |
| `tag` | VARCHAR | XBRL tag |
| `value_date` | DATE | Date of the value in the SEC data |
| `reason` | VARCHAR | Why the value is excluded |

## staging

### staging.filings

One row per annual report (10-K or 10-K/A) of the companies in `seeds.companies`.

| Column | Type | Description |
|---|---|---|
| `adsh` | VARCHAR | SEC accession number of the filing |
| `cik` | INTEGER | Company ID |
| `ticker` | VARCHAR | Stock ticker |
| `company_name` | VARCHAR | Company name |
| `industry` | VARCHAR | Industry |
| `sic` | VARCHAR | SEC industry code (not used for peer groups) |
| `form` | VARCHAR | `10-K` or `10-K/A` |
| `period_end` | DATE | Balance sheet date, rounded to month end by the SEC |
| `fiscal_year_end_mmdd` | VARCHAR | Fiscal year end as month and day, e.g. `0131` |
| `filed_date` | DATE | Official filing date |
| `accepted_at` | TIMESTAMP | Date and time the SEC accepted the filing |
| `source_quarter` | VARCHAR | Quarterly data set the filing comes from, e.g. `2026q1` |

### staging.financial_values

One row per consolidated USD value reported in these filings, without the values in
`seeds.excluded_values`.

| Column | Type | Description |
|---|---|---|
| `adsh` | VARCHAR | Filing the value comes from |
| `tag` | VARCHAR | XBRL tag |
| `tag_version` | VARCHAR | Taxonomy version, or the accession number for company-specific tags |
| `value_date` | DATE | Date the value refers to, rounded to month end |
| `duration_quarters` | INTEGER | 0 for balance sheet values, 4 for annual values, 1 for quarterly values |
| `value` | DECIMAL(28,4) | Amount in USD |

## intermediate

### intermediate.line_items

One row per company, line item and date, after mapping and deduplication.

| Column | Type | Description |
|---|---|---|
| `cik` | INTEGER | Company ID |
| `ticker` | VARCHAR | Stock ticker |
| `line_item` | VARCHAR | Line item from `seeds.tag_mapping` |
| `value_date` | DATE | Date the value refers to |
| `value` | DECIMAL(28,4) | Amount in USD |
| `source_tag` | VARCHAR | XBRL tag the value was taken from |
| `source_adsh` | VARCHAR | Filing the value was taken from |

### intermediate.annual_financials

One row per company and fiscal year, with the line items as columns. Only values
dated in the company's current fiscal year-end month are used.

| Column | Type | Description |
|---|---|---|
| `cik` | INTEGER | Company ID |
| `ticker` | VARCHAR | Stock ticker |
| `fiscal_year` | BIGINT | Fiscal year (see methodology) |
| `period_end` | DATE | End of the fiscal year |
| `revenue` | DECIMAL(28,4) | Total revenue |
| `cost_of_sales` | DECIMAL(28,4) | Cost of sales |
| `inventory` | DECIMAL(28,4) | Inventory at year end |
| `receivables` | DECIMAL(28,4) | Receivables at year end |
| `payables` | DECIMAL(28,4) | Payables at year end |

### intermediate.restated_values

One row per value used by the pipeline that was reported with differences of more than
5% in different filings. Exported to `output/restated_values.csv`, with ticker and
company name instead of the CIK.

| Column | Type | Description |
|---|---|---|
| `cik` | INTEGER | Company ID |
| `line_item` | VARCHAR | Line item |
| `tag` | VARCHAR | XBRL tag |
| `value_date` | DATE | Date the value refers to |
| `min_reported` | DECIMAL(28,4) | Lowest reported amount in USD |
| `max_reported` | DECIMAL(28,4) | Highest reported amount in USD |
| `max_difference` | DOUBLE | Highest / lowest amount - 1 |

## marts

### marts.working_capital_kpis

One row per company and fiscal year, 2015 to 2025. Exported to
`output/working_capital_kpis.csv`.

| Column | Type | Description |
|---|---|---|
| `cik`, `ticker`, `company_name`, `industry` | | Company |
| `fiscal_year` | BIGINT | Fiscal year |
| `period_end` | DATE | End of the fiscal year |
| `revenue`, `cost_of_sales` | DECIMAL(28,4) | Annual values in USD |
| `inventory`, `receivables`, `payables` | DECIMAL(28,4) | Year-end balances in USD |
| `avg_inventory`, `avg_receivables`, `avg_payables` | DOUBLE | Mean of opening and closing balance |
| `dio` | DOUBLE | Days inventory outstanding |
| `dso` | DOUBLE | Days sales outstanding |
| `dpo` | DOUBLE | Days payables outstanding |
| `ccc` | DOUBLE | Cash conversion cycle = DIO + DSO - DPO |
| `restated_inputs` | BOOLEAN | True if a closing figure or opening balance of the year was later restated by more than 5% |

## analysis

Views on top of `marts.working_capital_kpis`, each exported to `output/`.

| View | Grain | Content |
|---|---|---|
| `analysis.industry_benchmarks` | Company and fiscal year | CCC compared with the industry median and the median of all companies, with ranks |
| `analysis.ccc_trend` | Company and fiscal year | KPIs with the change in CCC vs. the prior year and vs. 2018 |
| `analysis.ccc_drivers` | Company and fiscal year | Change in CCC since 2018 split into inventory, receivables and payables effect, with the main driver |
| `analysis.cash_release_scenario` | Company, latest fiscal year | Cash released if DIO fell to the company's best DIO or the industry median |

## tests

| Object | Content |
|---|---|
| `tests.results` | One row per data test with the number of failing rows |
| `tests.filing_reconciliation` | One row per value used in the KPIs, compared with the company's own 10-K for that fiscal year |
