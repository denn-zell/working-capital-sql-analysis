-- Intermediate: one row per company and fiscal year, with all line items side by side.
-- Fiscal years ending before June 15 are assigned to the previous calendar year
-- (see docs/methodology.md).

CREATE OR REPLACE TABLE intermediate.annual_financials AS
SELECT
    cik,
    ticker,
    year(value_date)
        - CASE WHEN value_date < make_date(year(value_date), 6, 15) THEN 1 ELSE 0 END
        AS fiscal_year,
    value_date AS period_end,
    MAX(CASE WHEN line_item = 'revenue' THEN value END) AS revenue,
    MAX(CASE WHEN line_item = 'cost_of_sales' THEN value END) AS cost_of_sales,
    MAX(CASE WHEN line_item = 'inventory' THEN value END) AS inventory,
    MAX(CASE WHEN line_item = 'receivables' THEN value END) AS receivables,
    MAX(CASE WHEN line_item = 'payables' THEN value END) AS payables
FROM intermediate.line_items
GROUP BY cik, ticker, value_date;