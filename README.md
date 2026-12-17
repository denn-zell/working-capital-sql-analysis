# Working Capital Benchmarking: A SQL Analysis of the Cash Conversion Cycle

How long is cash tied up between paying suppliers and getting paid by customers?
This project answers that question for five large US companies over eleven fiscal
years. A SQL pipeline in DuckDB turns 146 million rows of raw SEC filing data into
validated working capital KPIs, benchmarks and scenarios.

## Key findings

Cash conversion cycle (CCC) in days, fiscal years 2015 to 2025:

| Company | Industry | 2015 | 2018 | 2021 | 2025 |
|---|---|---|---|---|---|
| Apple | Tech Hardware | -53.0 | -73.6 | -52.9 | -71.8 |
| Costco | Retail | 3.5 | 4.0 | -1.1 | 2.1 |
| Walmart | Retail | 11.1 | 1.8 | 3.5 | 3.2 |
| Tesla | Automotive | 49.3 | 8.1 | -15.3 | 13.9 |
| Nike | Consumer Goods | 88.1 | 86.8 | 101.3 | 96.4 |

- **Apple's suppliers finance its operations.** Apple's CCC was negative in every
  year, between -52.9 and -73.8 days. In 2025 it held 10.7 days of inventory and
  waited 32.1 days for customer payments, but took 114.7 days to pay its suppliers.
- **Costco sells its goods about when it pays for them.** Its CCC stayed between
  -1.1 and 6.4 days over the whole period, with about 30 days of inventory and
  about 30 days of payables.
- **Nike has not returned to its pre-pandemic level.** Its CCC rose from 86.8 days
  in 2018 to 96.4 days in 2025. Inventory is the main driver: 11.5 more days of
  inventory than in 2018, partly offset by paying suppliers later.
- **Tesla's improvement during the supply chain crisis did not last.** In 2021 its
  CCC was 23.4 days below 2018, mainly from fewer inventory days (-11.6) and longer
  payment terms with suppliers (-12.3). By 2025 it was 5.8 days above 2018 again.
- **At Walmart's scale, small changes matter.** Its CCC fell from 11.1 days in 2015
  to between 1.3 and 6.4 days since 2018. With $535 bn cost of sales in 2025, one
  day of inventory is worth about $1.5 bn.
- **Cash tied up in inventory:** if Tesla returned to its 2021 inventory days, it
  would release about $2.7 bn. For Nike, returning to its 2018 level would release
  $0.8 bn, about 11% of its inventory.

The cash figures show how much capital is tied up compared with a company's own best
year. They are not a forecast (see [limitations](docs/methodology.md#known-limitations)).

## The KPIs

| KPI | Formula | Meaning |
|---|---|---|
| DIO | average inventory / cost of sales x 365 | Days goods stay in inventory |
| DSO | average receivables / revenue x 365 | Days until customers pay |
| DPO | average payables / cost of sales x 365 | Days until suppliers are paid |
| CCC | DIO + DSO - DPO | Days cash is tied up in operations |

A lower CCC means less capital tied up. A negative CCC means suppliers effectively
finance the business.

## Data

[SEC Financial Statement Data Sets](https://www.sec.gov/data/financial-statement-data-sets):
the figures from the financial statements of all XBRL filings, published quarterly.
The pipeline uses all 47 quarterly files from 2015q1 to 2026q3 (about 24 GB unpacked)
and keeps the 58 annual reports (10-K) of the five companies. The raw data is not part
of the repository; [data/README.md](data/README.md) explains how to download it.

## Pipeline

```mermaid
flowchart LR
    A["SEC data sets<br/>2015q1 to 2026q3"] --> B["raw"]
    B --> C["staging"]
    S["seeds<br/>companies, tag mapping"] --> C
    S --> D
    C --> D["intermediate"]
    D --> E["marts"]
    E --> F["analysis"]
    F --> T["tests"]
    T --> O["output/*.csv"]
```

| Layer | What happens | Files |
|---|---|---|
| raw | Load the SEC files unchanged, all columns as text | [sql/01_raw](sql/01_raw) |
| seeds | Company list and tag mapping, maintained as CSV | [seeds](seeds) |
| staging | Keep the annual reports of the selected companies, cast types | [sql/02_staging](sql/02_staging) |
| intermediate | Map tags to line items, remove duplicates, assign fiscal years, pivot | [sql/03_intermediate](sql/03_intermediate) |
| marts | Average balances and KPIs per company and fiscal year | [sql/04_marts](sql/04_marts) |
| analysis | Benchmarks, trend, drivers, cash release scenario | [sql/05_analysis](sql/05_analysis) |
| tests | Data tests that stop the pipeline if a rule is broken | [sql/06_tests](sql/06_tests) |
| export | Write the results to `output/` | [sql/07_export](sql/07_export) |

## SQL highlights

- **Deduplication and tag priority:** every 10-K repeats prior-year figures, and
  companies use different tags for the same line item. Two `ROW_NUMBER()` window
  functions keep the most recent value per tag and then the preferred tag per line
  item. [01_int_line_items.sql](sql/03_intermediate/01_int_line_items.sql)
- **Pivot and fiscal year assignment:** values in long format become one row per
  company and year with conditional aggregation (`MAX(CASE WHEN ...)`); fiscal years
  ending in January to May are assigned to the previous calendar year.
  [02_int_annual_financials.sql](sql/03_intermediate/02_int_annual_financials.sql)
- **Opening balances with a gap check:** `LAG()` takes the prior-year balance, but
  only if that year really is the previous one, so a missing year can never produce
  a wrong average. [01_working_capital_kpis.sql](sql/04_marts/01_working_capital_kpis.sql)
- **Driver analysis:** the change in CCC since 2018 is split into inventory,
  receivables and payables effects, with the main driver identified per year.
  [03_ccc_drivers.sql](sql/05_analysis/03_ccc_drivers.sql)
- **Data tests:** ten checks, combined with `UNION ALL`, that stop the pipeline with
  `error()` before any result is exported.
  [01_data_tests.sql](sql/06_tests/01_data_tests.sql)

## Data quality

- **Data tests** run at the end of every pipeline run: no duplicate values, one row
  per company and year, all eleven years present, no missing KPIs, plausible ranges.
- **Validation against the original filings:** for one year per company, all five
  line items were compared with the 10-K. 23 of 25 values match exactly; the other
  two differ by less than 0.02% because of rounding in a later filing.
  [docs/validation.md](docs/validation.md)

## Methodology

The main decisions are documented in [docs/methodology.md](docs/methodology.md),
including the fiscal year convention, the handling of restated values, the tag
mapping across the 2018 revenue standard change (ASC 606) and the known limitations.
All tables and columns are described in [docs/data_dictionary.md](docs/data_dictionary.md).

## How to run

Requirements: [DuckDB CLI](https://duckdb.org) (tested with 2.0.1) and Windows
PowerShell for the download script.

1. Download the raw data (see [data/README.md](data/README.md)):

   ```
   powershell -ExecutionPolicy Bypass -File .\scripts\download_sec_data.ps1 -UserAgent "Your Name your.email@example.com"
   ```

2. Run the pipeline from the repository root:

   ```
   duckdb working_capital.duckdb
   .read sql/run_pipeline.sql
   ```

   A full run takes one to two minutes. The results are written to [output](output).

To analyze other companies, add them to [seeds/companies.csv](seeds/companies.csv)
and, if they use tags that are not mapped yet, to
[seeds/tag_mapping.csv](seeds/tag_mapping.csv).

## Repository structure

```
├── data/          download guide (raw data not included)
├── docs/          methodology, data dictionary, validation
├── output/        results as CSV
├── scripts/       download script
├── seeds/         company list and tag mapping
└── sql/           pipeline, one folder per layer, and run_pipeline.sql
```

## License

The code is released under the [MIT License](LICENSE). The SEC data is published by
a US government agency and is free to use.
