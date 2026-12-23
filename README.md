# Working Capital Benchmarking: A SQL Analysis of the Cash Conversion Cycle

How long is cash tied up between paying suppliers and getting paid by customers?
This project answers that question for 25 US companies in five industries over eleven
fiscal years. A SQL pipeline in DuckDB turns 146 million rows of raw SEC filing data
into validated working capital KPIs, benchmarks and scenarios. A
[Power BI dashboard](#dashboard) makes the results interactive.

## Key findings

Industry medians for fiscal year 2025, in days:

| Industry | DIO | DSO | DPO | CCC |
|---|---|---|---|---|
| Retail | 39.3 | 5.4 | 38.9 | 3.2 |
| Automotive | 74.4 | 47.8 | 55.9 | 37.8 |
| Tech Hardware | 60.1 | 56.3 | 58.2 | 58.8 |
| Apparel & Footwear | 119.0 | 21.7 | 63.3 | 101.3 |
| Semiconductors | 126.1 | 38.0 | 47.1 | 104.0 |

- **The business model sets the level.** Retailers tie up almost no cash: customers
  pay almost immediately, and goods stay in stock about as long as the retailers take
  to pay their suppliers. Semiconductor and apparel companies tie up their cash for
  more than three months, mostly in inventory.
- **After the chip shortage, inventories overshot.** The median inventory days rose
  from 95.8 (2018) to a peak of 137.4 (2024) in Semiconductors and from 33.7 to 67.5 in
  Tech Hardware, a pattern that fits the bullwhip effect: shortages lead to over-ordering,
  which shows up later as excess stock. In both industries, inventory is the main driver
  of the higher CCC since 2018. Apparel & Footwear also added inventory (median DIO peak
  of 126.1 in 2023) but largely offset it by paying suppliers later.
- **Only Apple and Amazon have a negative CCC in 2025** (-71.8 and -42.2 days): their
  suppliers effectively finance their operations. Over the eleven years, only five of
  the 25 companies ever had a negative CCC.
- **Some companies hold more than 200 days of inventory.** Arista Networks (230.1 days)
  and Texas Instruments (224.1 days) lead in 2025. Arista's inventory grew 8.5-fold
  since 2018, while its revenue grew 4.2-fold.
- **Deckers improved the most.** Its CCC fell from 96.1 days in 2018 to 35.9 days in
  2025, mainly from fewer inventory days (-30.3) in the years of HOKA's growth and
  longer payment terms with suppliers (-22.5).
- **Cash tied up in inventory:** if every company with inventory days above its
  industry median reached the median, about $20.9 bn would be released. More than half
  of it is at Home Depot ($12.8 bn), whose broad assortment explains part of the gap to
  grocery-focused retailers.

CCC medians over time, in days:

| Industry | 2015 | 2018 | 2021 | 2025 |
|---|---|---|---|---|
| Retail | 11.1 | 4.0 | 3.5 | 3.2 |
| Automotive | 38.5 | 33.1 | 27.9 | 37.8 |
| Tech Hardware | 49.1 | 41.3 | 23.5 | 58.8 |
| Apparel & Footwear | 92.1 | 96.1 | 101.3 | 101.3 |
| Semiconductors | 71.2 | 92.6 | 78.3 | 104.0 |

The cash figures show how much capital is tied up compared with a benchmark; they are
not a forecast. Industry peers can have different business models, and 6 of 275
company-years are affected by later restatements (see
[limitations](docs/methodology.md#known-limitations)).

## Dashboard

![Overview page of the dashboard: median CCC by industry and over time, largest changes since 2018 and excess inventory](docs/images/overview.png)

| Company deep dive | Benchmark | Cash release |
|---|---|---|
| [![Company page with KPIs, CCC trend and driver analysis for Deckers](docs/images/company.png)](docs/images/company.png) | [![Benchmark page with a CCC heatmap and a scatter chart of DIO and DPO](docs/images/benchmark.png)](docs/images/benchmark.png) | [![Cash release page with the scenario selection and the cash released per company](docs/images/cash_release.png)](docs/images/cash_release.png) |
| One company compared with its industry, and what drove its CCC since 2018 | All companies over eleven years, and whose suppliers finance the inventory | Cash released if inventory days fell to the industry median, the company's best year or a custom target |

The Power BI report reads the result files of the SQL pipeline directly from this
repository. Two fact tables and two dimension tables form a star schema; medians, ranks
and scenarios are DAX measures that react to the selected year, industry and company.

- **Without Power BI:** [working_capital_dashboard.pdf](powerbi/working_capital_dashboard.pdf)
  shows all four pages for fiscal year 2025.
- **With Power BI Desktop:** open `powerbi/working_capital_dashboard.pbip` and click
  *Refresh* to load the data (created with the September 2026 version).

The report is saved as a Power BI project (PBIP), so the data model and the pages are
text files that can be reviewed and compared in Git.

## Companies

| Retail | Tech Hardware | Automotive | Apparel & Footwear | Semiconductors |
|---|---|---|---|---|
| Walmart | Apple | Tesla | Nike | Intel |
| Costco | Cisco | Lear | Lululemon | Texas Instruments |
| Amazon | Garmin | Gentex | Deckers (UGG, HOKA) | NVIDIA |
| TJX (T.J. Maxx, TK Maxx) | NetApp | Goodyear | Columbia Sportswear | Analog Devices |
| Home Depot | Arista Networks | Allison Transmission | Ralph Lauren | Qualcomm |

Besides the five companies the project started with, 20 were selected from 36
candidates screened in the data for complete filings, a stable fiscal year end, no
large restatements and separately reported line items. The criteria and the excluded
candidates are documented in the [methodology](docs/methodology.md#company-selection).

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
and keeps the annual reports (10-K) of the 25 companies. The raw data is not part
of the repository; [data/README.md](data/README.md) explains how to download it.

## Pipeline

```mermaid
flowchart LR
    A["SEC data sets<br/>2015q1 to 2026q3"] --> B["raw"]
    B --> C["staging"]
    S["seeds<br/>companies, tag mapping,<br/>excluded values"] --> C
    S --> D
    C --> D["intermediate"]
    D --> E["marts"]
    E --> F["analysis"]
    F --> T["tests"]
    T --> O["output/*.csv"]
    O --> P["Power BI dashboard"]
```

| Layer | What happens | Files |
|---|---|---|
| raw | Load the SEC files unchanged, all columns as text | [sql/01_raw](sql/01_raw) |
| seeds | Company list, tag mapping and excluded values, maintained as CSV | [seeds](seeds) |
| staging | Keep the annual reports of the selected companies, cast types | [sql/02_staging](sql/02_staging) |
| intermediate | Map tags to line items, remove duplicates, assign fiscal years, pivot, find restated values | [sql/03_intermediate](sql/03_intermediate) |
| marts | Average balances and KPIs per company and fiscal year | [sql/04_marts](sql/04_marts) |
| analysis | Benchmarks, trend, drivers, cash release scenario | [sql/05_analysis](sql/05_analysis) |
| tests | Data tests that stop the pipeline if a rule is broken | [sql/06_tests](sql/06_tests) |
| export | Write the results to `output/` | [sql/07_export](sql/07_export) |

## SQL highlights

- **Deduplication and tag priority:** every 10-K repeats prior-year figures, and
  companies use different tags for the same line item. A `ROW_NUMBER()` window
  function keeps one value per company, line item and date: from the most recent
  filing first, then from the preferred tag. [01_int_line_items.sql](sql/03_intermediate/01_int_line_items.sql)
- **Pivot and fiscal year assignment:** values in long format become one row per
  company and year with conditional aggregation (`MAX(CASE WHEN ...)`); fiscal years
  ending in January to May are assigned to the previous calendar year.
  [02_int_annual_financials.sql](sql/03_intermediate/02_int_annual_financials.sql)
- **Opening balances with a gap check:** `LAG()` takes the prior-year balance, but
  only if that year really is the previous one, so a missing year can never produce
  a wrong average. [01_working_capital_kpis.sql](sql/04_marts/01_working_capital_kpis.sql)
- **Restatement check:** the same value is compared across all filings that report
  it; differences of more than 5% are collected and flagged with `EXISTS` in the KPI
  table. [03_int_restated_values.sql](sql/03_intermediate/03_int_restated_values.sql)
- **Driver analysis:** the change in CCC since 2018 is split into inventory,
  receivables and payables effects, with the main driver identified per year.
  [03_ccc_drivers.sql](sql/05_analysis/03_ccc_drivers.sql)
- **Data tests:** eleven checks, combined with `UNION ALL`, that stop the pipeline with
  `error()` before any result is exported.
  [01_data_tests.sql](sql/06_tests/01_data_tests.sql)

## Data quality

- **Data tests** run at the end of every pipeline run: no duplicate values, one row
  per company and year, all eleven years present, no missing KPIs, plausible ranges.
- **Validation against the original filings:** for ten company-years that cover all
  special cases, the five line items were compared with the 10-K. 48 of 50 values match
  exactly; the other two differ by less than 0.02% because of rounding in a later
  filing. [docs/validation.md](docs/validation.md)
- **Reconciliation of all values:** a query compares every value used in the KPIs with
  the company's own 10-K for that year. Of 1,375 values, 1,313 are identical, 25 differ
  only by rounding and 37 were changed by the company in a later filing.
  [02_filing_reconciliation.sql](sql/06_tests/02_filing_reconciliation.sql)
- **Restated values are flagged:** values that a company later restated by more than
  5% are listed in [output/restated_values.csv](output/restated_values.csv), and the
  affected company-years are marked in the results.

## Methodology

The main decisions are documented in [docs/methodology.md](docs/methodology.md),
including the company selection, the fiscal year convention, the handling of restated
values, the tag mapping across the 2018 revenue standard change (ASC 606) and the known
limitations.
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
├── docs/          methodology, data dictionary, validation, images
├── output/        results as CSV
├── powerbi/       Power BI project and PDF export of the dashboard
├── scripts/       download script
├── seeds/         company list, tag mapping and excluded values
└── sql/           pipeline, one folder per layer, and run_pipeline.sql
```

## License

The code is released under the [MIT License](LICENSE). The SEC data is published by
a US government agency and is free to use.
