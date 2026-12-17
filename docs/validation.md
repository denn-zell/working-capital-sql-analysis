# Validation

The pipeline output was checked against the original 10-K filings for one fiscal
year per company. The sample was chosen so that every special case is covered once.

| Company-year | Why it was chosen |
|---|---|
| Apple 2025 | Most recent year; vendor non-trade receivables must be excluded |
| Walmart 2025 (Walmart's fiscal 2026, ending January 2026) | Fiscal year ending in January; total revenues vs. net sales |
| Nike 2016 (Nike's fiscal 2017, ending May 2017) | Tags used before the 2018 revenue standard change; Nike's own inventory tag |
| Tesla 2018 | Value reported again, rounded, in the following year's 10-K |
| Costco 2017 | Membership fees in total revenue; 53-week fiscal year |

Fiscal years follow the convention described in the methodology, so they can differ
from the company's own name for the year.

## Results

All values in USD millions.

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
