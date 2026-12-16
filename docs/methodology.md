# Methodology

## Data source

SEC Financial Statement Data Sets, quarterly files 2015q1 to 2026q3. They contain
the figures from the primary financial statements (balance sheet, income statement,
cash flow statement) of all XBRL filings submitted to the SEC.

The files are tab-separated and use standard CSV quoting: values that contain tabs
or quotation marks are wrapped in double quotes.

## Scope

- Companies are listed in `seeds/companies.csv` and identified by their CIK.
  Company names change over time (e.g. "NIKE INC" and "NIKE, INC."), the CIK does not.
- Only annual reports are used (forms 10-K and 10-K/A).
- Only consolidated values in USD are used. Segment breakdowns and values reported
  for co-registrants are excluded.
- Analysis period: fiscal years 2015 to 2025.

## Fiscal year assignment

The `fy` field of the SEC data is not used because its definition is not stable over
time. For Walmart, the year ending January 2025 is labelled 2024, while the year
ending January 2026 is labelled 2026, so 2025 would be missing.

Instead, the fiscal year is derived from the balance sheet date: fiscal years that end
before June 15 are assigned to the previous calendar year. This follows the convention
used by Compustat.

| Company | Balance sheet date | Fiscal year |
|---|---|---|
| Walmart | 2026-01-31 | 2025 |
| Nike | 2026-05-31 | 2025 |
| Apple | 2025-09-30 | 2025 |
| Tesla | 2025-12-31 | 2025 |

Note that the SEC rounds all dates to the nearest month end.

## Duplicate values

Every 10-K repeats the prior-year figures for comparison, so most values appear in
two filings. These can differ, either because of restatements or because of a change
in rounding (Tesla reported inventory at 2018-12-31 as 3,113,446,000 in its 2018 10-K
and as 3,113,000,000 in its 2019 10-K).

Rule: for each company, line item, date and duration, the value from the most recently
accepted filing is used.

## Line items

| Line item | Definition |
|---|---|
| Inventory | Net inventory |
| Receivables | Trade receivables, net. If a company does not report them separately (e.g. Walmart), total current receivables are used. Apple's vendor non-trade receivables are excluded because they are owed by suppliers, not customers. |
| Payables | Trade payables |
| Revenue | Total revenue. Where a company reports both net sales and total revenue (e.g. Walmart, which adds membership and other income), total revenue is used. |
| Cost of sales | Cost of revenue / cost of goods sold |

Companies use different XBRL tags for the same line item. The tags are mapped to these
line items in the intermediate layer.

## KPI definitions

- DIO = average inventory / cost of sales x 365
- DSO = average receivables / revenue x 365
- DPO = average payables / cost of sales x 365
- CCC = DIO + DSO - DPO

Average balances are the mean of the opening and closing balance of the fiscal year.

## Industry classification

Industries are assigned in `seeds/companies.csv` instead of using SIC codes. The SIC
system dates from 1987 and is often too coarse for peer comparisons (Nike, for example,
is classified as a manufacturer of rubber and plastics footwear).

## Known limitations

- Because dates are rounded to month ends, 52/53-week fiscal years (Apple, Costco)
  cannot be detected. In 53-week years, revenue and cost of sales include one extra
  week, so DIO, DSO and DPO come out about 2% lower in those years.
- Balance sheet values are year-end snapshots. They can be affected by seasonality,
  e.g. retailers close their year after the holiday season when inventory is low.
- DPO is based on cost of sales because purchases are not reported directly.
- Peer groups are small, so industry medians are illustrative.
- The analysis only covers companies filing with the SEC under US GAAP.