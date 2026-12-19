-- Analysis: how each company's CCC compares with its industry and with all companies
-- in the same fiscal year. A lower CCC is better, so rank 1 is the lowest CCC.
-- With five companies per industry, the median is based on a small peer group.

CREATE SCHEMA IF NOT EXISTS analysis;

CREATE OR REPLACE VIEW analysis.industry_benchmarks AS
SELECT
    ticker,
    company_name,
    industry,
    fiscal_year,
    ccc,
    COUNT(*) OVER industry_year AS companies_in_industry,
    round(median(ccc) OVER industry_year, 1) AS industry_median_ccc,
    round(ccc - median(ccc) OVER industry_year, 1) AS ccc_vs_industry_median,
    RANK() OVER (PARTITION BY industry, fiscal_year ORDER BY ccc) AS rank_in_industry,
    round(median(ccc) OVER (PARTITION BY fiscal_year), 1) AS all_companies_median_ccc,
    RANK() OVER (PARTITION BY fiscal_year ORDER BY ccc) AS rank_overall
FROM marts.working_capital_kpis
WINDOW industry_year AS (PARTITION BY industry, fiscal_year);
