-- Data tests: each test counts the rows that break a rule, so 0 means pass.
-- The last statement raises an error if any test fails, which stops the pipeline.

CREATE SCHEMA IF NOT EXISTS tests;

CREATE OR REPLACE TABLE tests.results AS

SELECT 'seeds: CIK is unique in companies' AS test_name, COUNT(*) AS failures
FROM (SELECT cik FROM seeds.companies GROUP BY cik HAVING COUNT(*) > 1)

UNION ALL
SELECT 'seeds: each tag maps to only one line item', COUNT(*)
FROM (SELECT tag FROM seeds.tag_mapping GROUP BY tag HAVING COUNT(DISTINCT line_item) > 1)

UNION ALL
SELECT 'seeds: every excluded value exists in the raw data', COUNT(*)
FROM seeds.excluded_values AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM raw.num AS n
    WHERE n.adsh = e.adsh
      AND n.tag = e.tag
      AND n.ddate = strftime(e.value_date, '%Y%m%d')
)

UNION ALL
SELECT 'staging: one 10-K per company and period', COUNT(*)
FROM (
    SELECT cik, period_end FROM staging.filings
    WHERE form = '10-K'
    GROUP BY cik, period_end HAVING COUNT(*) > 1
)

UNION ALL
SELECT 'intermediate: one value per company, line item and date', COUNT(*)
FROM (
    SELECT cik, line_item, value_date FROM intermediate.line_items
    GROUP BY cik, line_item, value_date HAVING COUNT(*) > 1
)

UNION ALL
SELECT 'intermediate: one row per company and fiscal year', COUNT(*)
FROM (
    SELECT cik, fiscal_year FROM intermediate.annual_financials
    GROUP BY cik, fiscal_year HAVING COUNT(*) > 1
)

UNION ALL
SELECT 'marts: every company has all 11 fiscal years', COUNT(*)
FROM seeds.companies AS c
LEFT JOIN (
    SELECT cik, COUNT(*) AS years FROM marts.working_capital_kpis GROUP BY cik
) AS k ON c.cik = k.cik
WHERE coalesce(k.years, 0) <> 11

UNION ALL
SELECT 'marts: no missing KPI', COUNT(*)
FROM marts.working_capital_kpis
WHERE dio IS NULL OR dso IS NULL OR dpo IS NULL OR ccc IS NULL

UNION ALL
SELECT 'marts: revenue and cost of sales are positive', COUNT(*)
FROM marts.working_capital_kpis
WHERE revenue <= 0 OR cost_of_sales <= 0

UNION ALL
SELECT 'marts: balances are not negative', COUNT(*)
FROM marts.working_capital_kpis
WHERE inventory < 0 OR receivables < 0 OR payables < 0

UNION ALL
SELECT 'marts: DIO, DSO and DPO between 0 and 365 days', COUNT(*)
FROM marts.working_capital_kpis
WHERE dio NOT BETWEEN 0 AND 365
   OR dso NOT BETWEEN 0 AND 365
   OR dpo NOT BETWEEN 0 AND 365;

SELECT test_name, failures, CASE WHEN failures = 0 THEN 'pass' ELSE 'FAIL' END AS status
FROM tests.results;

SELECT error('Data tests failed, see tests.results')
FROM tests.results
WHERE failures > 0
LIMIT 1;