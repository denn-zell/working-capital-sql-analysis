-- Analysis: how the CCC of each company developed over time.
-- 2018 is used as the pre-pandemic baseline: it is the last fiscal year that ends
-- before 2020 for all companies (Nike's fiscal 2019 already runs until May 2020).

CREATE OR REPLACE VIEW analysis.ccc_trend AS
SELECT
    ticker,
    company_name,
    industry,
    fiscal_year,
    dio,
    dso,
    dpo,
    ccc,
    round(ccc - LAG(ccc) OVER company_years, 1) AS ccc_change_vs_prior_year,
    round(ccc - max(ccc) FILTER (WHERE fiscal_year = 2018) OVER (PARTITION BY cik), 1)
        AS ccc_change_vs_2018
FROM marts.working_capital_kpis
WINDOW company_years AS (PARTITION BY cik ORDER BY fiscal_year);