# Data

The raw data is not part of this repository because of its size (about 30 GB
unpacked). It comes from the SEC Financial Statement Data Sets:
https://www.sec.gov/data/financial-statement-data-sets

## Quarters used

All quarterly files from 2015q1 to 2026q3 (47 quarters). They cover the 10-K filings
for fiscal years 2015 to 2025 of all companies in `seeds/companies.csv`, including
the opening balances for 2015 and later corrections of prior-year figures.

## Download

From the repository root on Windows:

    powershell -ExecutionPolicy Bypass -File .\scripts\download_sec_data.ps1 -UserAgent "Your Name your.email@example.com"

The SEC asks automated tools to identify themselves with a name and an email address.
The script skips quarters that already exist, so it can be run again after an
interruption.

To download the files manually instead, save each quarterly ZIP file from the page
above and extract it into its own folder:

    data/raw/2015q1/num.txt
    data/raw/2015q1/sub.txt
    ...
    data/raw/2026q3/num.txt
    data/raw/2026q3/sub.txt

## Files

Each quarter contains four tab-separated files. The pipeline loads two of them:

| File | Content | Used |
|---|---|---|
| `sub.txt` | One row per filing: company, form type, balance sheet date, filing date | yes |
| `num.txt` | One row per reported value: tag, date, duration, unit, amount | yes |
| `pre.txt` | How each value is presented in the filing | no |
| `tag.txt` | Definitions of the tags | no |

The SEC documents all fields in its data set description, linked on the page above.
