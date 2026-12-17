-- Analysis: which lever drove the change in CCC compared with 2018.
-- Each effect is the change in days that the component adds to the CCC:
-- more inventory days or receivable days raise the CCC, more payable days lower it.
-- The three effects add up to the CCC change. Because the KPIs are rounded in the
-- mart, the total can differ from analysis.ccc_trend by a few tenths of a day.

CREATE OR REPLACE VIEW analysis.ccc_drivers AS
WITH baseline AS (
    SELECT cik, dio AS dio_2018, dso AS dso_2018, dpo AS dpo_2018
    FROM marts.working_capital_kpis
    WHERE fiscal_year = 2018
),

effects AS (
    SELECT
        k.ticker,
        k.company_name,
        k.industry,
        k.fiscal_year,
        round(k.dio - b.dio_2018, 1) AS inventory_effect,
        round(k.dso - b.dso_2018, 1) AS receivables_effect,
        round(b.dpo_2018 - k.dpo, 1) AS payables_effect
    FROM marts.working_capital_kpis AS k
    JOIN baseline AS b
        USING (cik)
)

SELECT
    *,
    round(inventory_effect + receivables_effect + payables_effect, 1) AS ccc_change_vs_2018,
    CASE
        WHEN fiscal_year = 2018 THEN NULL
        WHEN abs(inventory_effect) >= abs(receivables_effect)
         AND abs(inventory_effect) >= abs(payables_effect) THEN 'inventory'
        WHEN abs(receivables_effect) >= abs(payables_effect) THEN 'receivables'
        ELSE 'payables'
    END AS main_driver
FROM effects;
