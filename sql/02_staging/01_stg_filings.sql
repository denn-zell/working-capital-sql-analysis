-- Staging: annual reports (10-K and amendments) of the companies listed in
-- seeds.companies, with all columns cast to proper types.
-- fy is left out on purpose: its meaning changed over time.

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE TABLE staging.filings AS
SELECT
    s.adsh,
    c.cik,
    c.ticker,
    c.company_name,
    c.industry,
    s.sic,
    s.form,
    strptime(s.period, '%Y%m%d')::DATE AS period_end,
    s.fye AS fiscal_year_end_mmdd,
    strptime(s.filed, '%Y%m%d')::DATE AS filed_date,
    CAST(s.accepted AS TIMESTAMP) AS accepted_at,
    regexp_extract(s.filename, '(\d{4}q\d)', 1) AS source_quarter
FROM raw.sub AS s
JOIN seeds.companies AS c
    ON CAST(s.cik AS INTEGER) = c.cik
WHERE s.form IN ('10-K', '10-K/A');