# Validation

The pipeline output was checked against the original 10-K filings in two rounds:
first for one fiscal year of each of the five initial companies, then for five
company-years that cover the special cases added with the expansion to 25 companies.
In total, 50 values from ten company-years were compared.

Fiscal years follow the convention described in the methodology, so they can differ
from the company's own name for the year. All values in USD millions.

## Round 1: initial companies

| Company-year | Why it was chosen |
|---|---|
| Apple 2025 | Most recent year; vendor non-trade receivables must be excluded |
| Walmart 2025 (Walmart's fiscal 2026, ending January 2026) | Fiscal year ending in January; total revenues vs. net sales |
| Nike 2016 (Nike's fiscal 2017, ending May 2017) | Tags used before the 2018 revenue standard change; finished goods inventory tag |
| Tesla 2018 | Value reported again, rounded, in the following year's 10-K |
| Costco 2017 | Membership fees in total revenue; 53-week fiscal year |

| Company-year | Line item | Pipeline | 10-K | Match |
|---|---|---|---|---|
| Apple 2025 | Revenue | 416,161 | 416,161 | yes |
| Apple 2025 | Cost of sales | 220,960 | 220,960 | yes |
| Apple 2025 | Inventory | 5,718 | 5,718 | yes |
| Apple 2025 | Receivables | 39,777 | 39,777 | yes |
| Apple 2025 | Payables | 69,860 | 69,860 | yes |
| Walmart 2025 | Revenue | 713,163 | 713,163 | yes |
| Walmart 2025 | Cost of sales | 535,395 | 535,395 | yes |
| Walmart 2025 | Inventory | 58,851 | 58,851 | yes |
| Walmart 2025 | Receivables | 11,172 | 11,172 | yes |
| Walmart 2025 | Payables | 63,061 | 63,061 | yes |
| Nike 2016 | Revenue | 34,350 | 34,350 | yes |
| Nike 2016 | Cost of sales | 19,038 | 19,038 | yes |
| Nike 2016 | Inventory | 5,055 | 5,055 | yes |
| Nike 2016 | Receivables | 3,677 | 3,677 | yes |
| Nike 2016 | Payables | 2,048 | 2,048 | yes |
| Tesla 2018 | Revenue | 21,461 | 21,461 | yes |
| Tesla 2018 | Cost of sales | 17,419 | 17,419 | yes |
| Tesla 2018 | Inventory | 3,113 | 3,113.4 | rounding, see below |
| Tesla 2018 | Receivables | 949 | 949 | yes |
| Tesla 2018 | Payables | 3,405 | 3,404.5 | rounding, see below |
| Costco 2017 | Revenue | 129,025 | 129,025 | yes |
| Costco 2017 | Cost of sales | 111,882 | 111,882 | yes |
| Costco 2017 | Inventory | 9,834 | 9,834 | yes |
| Costco 2017 | Receivables | 1,432 | 1,432 | yes |
| Costco 2017 | Payables | 9,608 | 9,608 | yes |

## Round 2: expansion to 25 companies

| Company-year | Why it was chosen |
|---|---|
| TJX 2015 (TJX's fiscal 2016, ending January 2016) | Company-specific cost of sales tag that includes buying and occupancy costs |
| TJX 2024 (TJX's fiscal 2025, ending February 2025) | Revenue tag "including assessed tax" |
| Deckers 2015 (Deckers' fiscal 2016, ending March 2016) | First full year after the change of the fiscal year end; pre-2018 revenue tag; trade payables tag |
| Qualcomm 2025 | Receivables reported under a combined tag |
| NVIDIA 2025 (NVIDIA's fiscal 2026, ending January 2026) | New industry (Semiconductors) |

| Company-year | Line item | Pipeline | 10-K | Match |
|---|---|---|---|---|
| TJX 2015 | Revenue | 30,945 | 30,945 | yes |
| TJX 2015 | Cost of sales | 22,035 | 22,035 | yes |
| TJX 2015 | Inventory | 3,695 | 3,695 | yes |
| TJX 2015 | Receivables | 238 | 238 | yes |
| TJX 2015 | Payables | 2,203 | 2,203 | yes |
| TJX 2024 | Revenue | 56,360 | 56,360 | yes |
| TJX 2024 | Cost of sales | 39,112 | 39,112 | yes |
| TJX 2024 | Inventory | 6,421 | 6,421 | yes |
| TJX 2024 | Receivables | 549 | 549 | yes |
| TJX 2024 | Payables | 4,257 | 4,257 | yes |
| Deckers 2015 | Revenue | 1,875 | 1,875 | yes |
| Deckers 2015 | Cost of sales | 1,029 | 1,029 | yes |
| Deckers 2015 | Inventory | 300 | 300 | yes |
| Deckers 2015 | Receivables | 160 | 160 | yes |
| Deckers 2015 | Payables | 101 | 101 | yes |
| Qualcomm 2025 | Revenue | 44,284 | 44,284 | yes |
| Qualcomm 2025 | Cost of sales | 19,738 | 19,738 | yes |
| Qualcomm 2025 | Inventory | 6,526 | 6,526 | yes |
| Qualcomm 2025 | Receivables | 4,315 | 4,315 | yes |
| Qualcomm 2025 | Payables | 2,791 | 2,791 | yes |
| NVIDIA 2025 | Revenue | 215,938 | 215,938 | yes |
| NVIDIA 2025 | Cost of sales | 62,475 | 62,475 | yes |
| NVIDIA 2025 | Inventory | 21,403 | 21,403 | yes |
| NVIDIA 2025 | Receivables | 38,466 | 38,466 | yes |
| NVIDIA 2025 | Payables | 9,812 | 9,812 | yes |

## Notes

- Tesla reported its 2018 balance sheet in thousands. Its 2019 10-K repeats the 2018
  figures rounded to millions. Following the rule that the most recent filing wins,
  the pipeline uses the rounded values. The difference is below 0.02%.
- Apple's balance sheet shows vendor non-trade receivables (33,180) directly below
  trade receivables. They are correctly excluded.
- Nike's inventory tag (InventoryFinishedGoodsNetOfReserves) equals total inventories
  on the balance sheet.
- Walmart and Costco: the pipeline uses total revenue including membership income,
  not net sales.
- Costco's 10-K states "53 Weeks Ended September 3, 2017". In the SEC data the date
  is rounded to 2017-08-31, which confirms the limitation described in the methodology.
- TJX: the tag RevenueFromContractWithCustomerIncludingAssessedTax holds net sales as
  reported in the income statement, not an amount that includes sales taxes.
- Qualcomm: the tag AccountsAndOtherReceivablesNetCurrent equals "Accounts receivable,
  net" on the balance sheet.
- Deckers' 10-K presents a "quarter ended (transition period) March 31, 2014", which
  confirms the change of the fiscal year end that the intermediate layer handles.
- TJX's fiscal 2016 and Deckers' fiscal 2016 reports are in thousands; the values above
  are rounded to millions.
