-- Intermediate: one row per company and fiscal year, with all line items side by side.
-- Fiscal years ending in January to May are assigned to the previous calendar year,
-- following the Compustat convention (see docs/methodology.md).
-- Only values dated in the company's current fiscal year-end month are kept. This drops
-- values from before a change of the fiscal year end (Deckers moved from December to
-- March in 2014).

CREATE OR REPLACE TABLE intermediate.annual_financials AS
WITH fiscal_year_end_months AS (
    SELECT cik, arg_max(month(period_end), accepted_at) AS fiscal_year_end_month
    FROM staging.filings
    GROUP BY cik
)

SELECT
    l.cik,
    l.ticker,
    year(l.value_date) - CASE WHEN month(l.value_date) <= 5 THEN 1 ELSE 0 END AS fiscal_year,
    l.value_date AS period_end,
    MAX(CASE WHEN l.line_item = 'revenue' THEN l.value END) AS revenue,
    MAX(CASE WHEN l.line_item = 'cost_of_sales' THEN l.value END) AS cost_of_sales,
    MAX(CASE WHEN l.line_item = 'inventory' THEN l.value END) AS inventory,
    MAX(CASE WHEN l.line_item = 'receivables' THEN l.value END) AS receivables,
    MAX(CASE WHEN l.line_item = 'payables' THEN l.value END) AS payables
FROM intermediate.line_items AS l
JOIN fiscal_year_end_months AS m
    ON l.cik = m.cik
   AND month(l.value_date) = m.fiscal_year_end_month
GROUP BY l.cik, l.ticker, l.value_date;
