-- Marts: working capital KPIs per company and fiscal year (2015-2025).
-- Balances are averaged over opening and closing balance. The opening balance is
-- the closing balance of the previous fiscal year; if that year is missing, the
-- average and the KPIs stay empty instead of using an older year.
-- restated_inputs marks company-years where an input value (closing figures, or an
-- opening balance) was later restated by more than 5% (see intermediate.restated_values).

CREATE SCHEMA IF NOT EXISTS marts;

CREATE OR REPLACE TABLE marts.working_capital_kpis AS
WITH balances AS (
    SELECT
        a.*,
        LAG(a.fiscal_year) OVER w AS prev_fiscal_year,
        LAG(a.period_end) OVER w AS prev_period_end,
        LAG(a.inventory) OVER w AS opening_inventory,
        LAG(a.receivables) OVER w AS opening_receivables,
        LAG(a.payables) OVER w AS opening_payables
    FROM intermediate.annual_financials AS a
    WINDOW w AS (PARTITION BY a.cik ORDER BY a.fiscal_year)
),

averages AS (
    SELECT
        *,
        CASE WHEN prev_fiscal_year = fiscal_year - 1
             THEN (opening_inventory + inventory) / 2 END AS avg_inventory,
        CASE WHEN prev_fiscal_year = fiscal_year - 1
             THEN (opening_receivables + receivables) / 2 END AS avg_receivables,
        CASE WHEN prev_fiscal_year = fiscal_year - 1
             THEN (opening_payables + payables) / 2 END AS avg_payables
    FROM balances
),

kpis AS (
    SELECT
        *,
        avg_inventory / cost_of_sales * 365 AS dio,
        avg_receivables / revenue * 365 AS dso,
        avg_payables / cost_of_sales * 365 AS dpo
    FROM averages
)

SELECT
    k.cik,
    k.ticker,
    c.company_name,
    c.industry,
    k.fiscal_year,
    k.period_end,
    k.revenue,
    k.cost_of_sales,
    k.inventory,
    k.receivables,
    k.payables,
    k.avg_inventory,
    k.avg_receivables,
    k.avg_payables,
    round(k.dio, 1) AS dio,
    round(k.dso, 1) AS dso,
    round(k.dpo, 1) AS dpo,
    round(k.dio + k.dso - k.dpo, 1) AS ccc,
    EXISTS (
        SELECT 1
        FROM intermediate.restated_values AS r
        WHERE r.cik = k.cik
          AND (r.value_date = k.period_end
               OR (r.value_date = k.prev_period_end
                   AND r.line_item IN ('inventory', 'receivables', 'payables')))
    ) AS restated_inputs
FROM kpis AS k
JOIN seeds.companies AS c
    ON k.cik = c.cik
WHERE k.fiscal_year BETWEEN 2015 AND 2025;
