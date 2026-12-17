# Methodology

## Data source

SEC Financial Statement Data Sets, quarterly files 2015q1 to 2026q3. They contain
the figures from the primary financial statements (balance sheet, income statement,
cash flow statement) of all XBRL filings submitted to the SEC.

The files are tab-separated and use standard CSV quoting: values that contain tabs
or quotation marks are wrapped in double quotes.

## Scope

- Companies are listed in `seeds/companies.csv` and identified by their CIK.
  Company names change over time (e.g. "NIKE INC" and "NIKE, INC."), but the CIK does not.
- Only annual reports are used (forms 10-K and 10-K/A).
- Only consolidated values in USD are used. Segment breakdowns and values reported
  for co-registrants are excluded.
- Analysis period: fiscal years 2015 to 2025.

## Fiscal year assignment

The `fy` field of the SEC data is not used because its definition is not stable over
time. For Walmart, the year ending January 2025 is labeled 2024, while the year
ending January 2026 is labeled 2026, so 2025 would be missing.

Instead, the fiscal year is derived from the balance sheet date, following the
Compustat convention: fiscal years ending in January to May are assigned to the
previous calendar year. The SEC rounds all dates to the nearest month end, so a fiscal
year that ends in the first half of June appears as May 31.

| Company | Balance sheet date | Fiscal year |
|---|---|---|
| Walmart | 2026-01-31 | 2025 |
| Nike | 2026-05-31 | 2025 |
| Apple | 2025-09-30 | 2025 |
| Tesla | 2025-12-31 | 2025 |

This label can differ from the company's own name for the year. Walmart and Nike both
call the years in the table above "fiscal 2026".

## Duplicate values

Every 10-K repeats the prior-year figures for comparison, so most values appear in
two filings. These can differ, either because of restatements or because of a change
in rounding (Tesla reported inventory at 2018-12-31 as 3,113,446,000 in its 2018 10-K
and as 3,113,000,000 in its 2019 10-K).

Rule: for each company, XBRL tag and date, the value from the most recently accepted
filing is used.

## Line items

| Line item | Definition |
|---|---|
| Inventory | Net inventory |
| Receivables | Trade receivables, net. If a company does not report them separately (e.g. Walmart), total current receivables are used. Apple's vendor non-trade receivables are excluded because they are owed by suppliers, not customers. |
| Payables | Trade payables |
| Revenue | Total revenue. Where a company reports both net sales and total revenue (e.g. Walmart, which adds membership and other income), total revenue is used. |
| Cost of sales | Cost of revenue / cost of goods sold |

Companies use different XBRL tags for the same line item, and the revenue tags changed
with the new revenue standard (ASC 606) in 2018. `seeds/tag_mapping.csv` maps each tag
to a line item and gives it a priority. If a company reports several mapped tags for
the same line item and date, the tag with the lowest priority number is used, e.g.
`Revenues` before `RevenueFromContractWithCustomerExcludingAssessedTax`.

## KPI definitions

- DIO = average inventory / cost of sales x 365
- DSO = average receivables / revenue x 365
- DPO = average payables / cost of sales x 365
- CCC = DIO + DSO - DPO

Average balances are the mean of the opening and closing balance of the fiscal year.
If the previous fiscal year is missing, no average and no KPIs are calculated.

## Analyses

- **Industry benchmarks:** CCC compared with the industry median and with the median of
  all companies in the same year. A lower CCC is better, so rank 1 is the lowest CCC.
- **Trend:** change in CCC compared with the prior year and with 2018. 2018 is the last
  fiscal year that ends before 2020 for all companies, so it serves as the
  pre-pandemic baseline (Nike's fiscal 2019 already runs until May 2020).
- **Drivers:** the change in CCC since 2018 is split into an inventory, a receivables
  and a payables effect, which add up to the total change. Longer payment terms with
  suppliers lower the CCC, so the payables effect is the decrease in DPO.
- **Cash release scenario:** cash that would be released in the latest fiscal year if
  a company brought its DIO down to its own best DIO in the analysis period, or to the
  industry median (only for industries with at least three companies):
  (DIO - target DIO) / 365 x cost of sales.

## Data quality

- `sql/06_tests/` contains data tests that run at the end of the pipeline and stop it
  if a rule is broken, e.g. duplicate values or missing fiscal years.
- `docs/validation.md` compares the pipeline output with the original 10-K filings.

## Known limitations

- Because dates are rounded to month ends, 52/53-week fiscal years (Apple, Costco)
  cannot be detected. In 53-week years, revenue and cost of sales include one extra
  week, so DIO, DSO and DPO come out about 2% lower in those years.
- Balance sheet values are year-end snapshots. They can be affected by seasonality,
  e.g. retailers close their year after the holiday season when inventory is low.
- DPO is based on cost of sales because purchases are not reported directly.
- Peer groups are small, so industry medians are illustrative.
- When all three driver effects are only a few days, the main driver says little.
- The cash release scenario shows how much capital is tied up compared with a
  benchmark. It is not a forecast: a company's best year may reflect a different
  business mix that cannot be restored.
- The analysis only covers companies filing with the SEC under US GAAP.
