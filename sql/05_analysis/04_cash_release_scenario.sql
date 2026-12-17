-- Analysis: how much cash would be released in the latest fiscal year if a company
-- brought its inventory days (DIO) down to a benchmark:
--   1. its own best DIO in the analysis period
--   2. the industry median, only shown for industries with at least 3 companies
-- Released cash = (DIO - target DIO) / 365 x cost of sales. A company that is already
-- at or below the target releases nothing.

CREATE OR REPLACE VIEW analysis.cash_release_scenario AS
WITH company_best AS (
    SELECT
        cik,
        min(dio) AS best_dio,
        arg_min(fiscal_year, dio) AS best_dio_year
    FROM marts.working_capital_kpis
    GROUP BY cik
),

industry_medians AS (
    SELECT
        industry,
        fiscal_year,
        median(dio) AS industry_median_dio,
        COUNT(*) AS companies_in_industry
    FROM marts.working_capital_kpis
    GROUP BY industry, fiscal_year
),

latest_year AS (
    SELECT *
    FROM marts.working_capital_kpis
    WHERE fiscal_year = (SELECT max(fiscal_year) FROM marts.working_capital_kpis)
)

SELECT
    l.ticker,
    l.company_name,
    l.industry,
    l.fiscal_year,
    l.dio,
    b.best_dio,
    b.best_dio_year,
    round(greatest(l.dio - b.best_dio, 0) / 365 * l.cost_of_sales / 1000000)
        AS cash_release_to_own_best_m,
    CASE WHEN m.companies_in_industry >= 3
         THEN round(m.industry_median_dio, 1) END AS industry_median_dio,
    CASE WHEN m.companies_in_industry >= 3
         THEN round(greatest(l.dio - m.industry_median_dio, 0) / 365 * l.cost_of_sales / 1000000)
    END AS cash_release_to_industry_median_m
FROM latest_year AS l
JOIN company_best AS b
    USING (cik)
JOIN industry_medians AS m
    ON l.industry = m.industry
   AND l.fiscal_year = m.fiscal_year;