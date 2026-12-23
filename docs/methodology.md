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

## Company selection

The analysis covers 25 companies in five industries with five companies each, so that
every industry median is based on the same number of peers. Industries are assigned in
`seeds/companies.csv` instead of using SIC codes. The SIC system dates from 1987 and is
often too coarse for peer comparisons (Nike, for example, is classified as a
manufacturer of rubber and plastics footwear).

The project started with five companies (Walmart, Costco, Apple, Tesla and Nike).
Besides these, 36 candidates were screened in the data. A candidate was only
included if:

- it filed a 10-K for every fiscal year of the analysis period and never changed its
  fiscal year end within it (no transition reports),
- its inventory, receivables and payables figures were not restated by more than 5%
  across several years, which usually indicates a spin-off or divestiture, and not by
  an extreme amount in a single year. Smaller one-time restatements (at most 15% among
  the included companies) are flagged instead (see [Restated values](#restated-values)),
- it reports inventory, receivables, payables, revenue and cost of sales as separate
  positions. Receivables may include other receivables (as at Walmart and Qualcomm),
  but payables must not be combined with accrued liabilities, which would overstate
  the DPO.

Companies with large captive finance businesses (e.g. Ford, General Motors) and
companies that do not file a 10-K with the SEC were not considered.

Examples of excluded candidates:

| Candidate | Reason |
|---|---|
| HP Inc | Separation from Hewlett Packard Enterprise in November 2015; restated values of up to 177% |
| Aptiv, BorgWarner, Dana, Autoliv, Visteon | Spin-offs or divestitures; values restated by more than 30% over several years |
| Target | No receivables reported on the balance sheet |
| Micron | Payables reported only together with accrued liabilities |
| Logitech | Receivables restated by 49% in one year |

Automotive consists of Tesla and four suppliers, because the other US car manufacturers
have captive finance businesses.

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

Only values dated in a company's current fiscal year-end month are used. Deckers moved
its fiscal year end from December to March in 2014; its December values from before
the change are therefore dropped.

## Duplicate values

Every 10-K repeats the prior-year figures for comparison, so most values appear in
two filings. These can differ, either because of restatements or because of a change
in rounding (Tesla reported inventory at 2018-12-31 as 3,113,446,000 in its 2018 10-K
and as 3,113,000,000 in its 2019 10-K).

Rule: for each company, line item and date, the value from the most recently accepted
filing is used. If this filing reports several mapped tags for the line item, the tag
priority decides (see [Line items](#line-items)). The filing comes before the tag because
some companies changed their revenue tag when they restated prior years for ASC 606:
Analog Devices reported revenue of 5,108 million for fiscal 2017 in its 2017 and 2018
10-Ks (`SalesRevenueNet`, then `Revenues`) and 5,246 million in its 2019 10-K
(`RevenueFromContractWithCustomerExcludingAssessedTax`).

## Excluded values

Single values in the SEC data that are known to be wrong are listed with a reason in
`seeds/excluded_values.csv` and dropped in the staging layer. Currently this affects two
values: Cisco adopted ASC 606 on July 29, 2018, one day after its fiscal year end. Its
2019 10-K reports both the year-end balances (inventory 1,846 million, receivables 5,554
million) and the adjusted opening balances of the next day (1,544 and 5,450 million).
Because the SEC rounds both dates to July 31, only the opening balances are left in the
data set for this filing. They are excluded, so the pipeline uses the year-end balances
from Cisco's 2018 10-K.

## Restated values

If a value used by the pipeline was reported with differences of more than 5% in
different filings, it is listed in `output/restated_values.csv`, and the affected
company-years are marked with `restated_inputs` in `output/working_capital_kpis.csv`.
A company-year is affected if one of its closing figures or opening balances was
restated. The KPIs still use the most recent figure. In the current data, 6 of 275
company-years are marked.

## Line items

| Line item | Definition |
|---|---|
| Inventory | Net inventory |
| Receivables | Trade receivables, net. If a company does not report them separately (e.g. Walmart, Qualcomm), total current receivables are used. Apple's vendor non-trade receivables are excluded because they are owed by suppliers, not customers. |
| Payables | Trade payables |
| Revenue | Total revenue. Where a company reports both net sales and total revenue (e.g. Walmart, which adds membership and other income), total revenue is used. |
| Cost of sales | Cost of revenue / cost of goods sold, as reported. Some retailers include buying and occupancy costs (e.g. TJX). |

Companies use different XBRL tags for the same line item, and the revenue tags changed
with the new revenue standard (ASC 606) in 2018. `seeds/tag_mapping.csv` maps each tag
to a line item and gives it a priority. If a company reports several mapped tags for
the same line item and date in one filing, the tag with the lowest priority number is used, e.g.
`Revenues` before `RevenueFromContractWithCustomerExcludingAssessedTax`. Tags that only
cover part of a line item for some companies get a low priority; Tesla, for example,
reported automotive revenue under `SalesRevenueGoodsNet`, which is only used when a
company reports no other revenue tag.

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
- `docs/validation.md` compares the pipeline output with the original 10-K filings and
  contains the results of the reconciliation of all values.

## Known limitations

- Because dates are rounded to month ends, 52/53-week fiscal years (e.g. Apple, Costco)
  cannot be detected. In 53-week years, revenue and cost of sales include one extra
  week, so DIO, DSO and DPO come out about 2% lower in those years.
- Balance sheet values are year-end snapshots. They can be affected by seasonality,
  e.g. retailers close their year after the holiday season when inventory is low.
- DPO is based on cost of sales because purchases are not reported directly.
- Payables can include amounts that are not related to cost of sales, e.g. payables
  for capital expenditures. Intel's payables more than doubled from 2018 to 2025 while
  cost of sales grew by 27%, which raises its DPO.
- Cost of sales is not defined the same way by every company (see TJX above), which
  limits comparability of DIO and DPO across companies.
- Industry peers can have different business models. Home Depot's broad assortment
  leads to higher inventory days than those of grocery-focused retailers, so part of
  its gap to the retail median reflects the business model, not inefficiency.
- Automotive compares Tesla with suppliers, not with other car manufacturers.
- Peer groups of five companies are small, so a single company can move an industry
  median noticeably.
- DPO depends on how a company splits its liabilities. Very low values, such as
  Lululemon's 3.4 days in 2015, can mean that part of the amounts owed to suppliers
  is reported in other positions.
- When all three driver effects are only a few days, the main driver says little.
- The cash release scenario shows how much capital is tied up compared with a
  benchmark. It is not a forecast: a company's best year may reflect a different
  business mix that cannot be restored.
- The analysis only covers companies filing with the SEC under US GAAP.
