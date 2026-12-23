-- Check: compares every value used in the KPIs with the figure in the company's own
-- 10-K for that fiscal year. A difference means that a later filing reported another
-- amount. This is expected for restatements, but it also uncovers wrong values, which
-- are then listed in seeds/excluded_values.csv. See docs/validation.md for the results.
--
-- Show all differences:
--   SELECT * FROM tests.filing_reconciliation WHERE used_value <> own_10k_value;

CREATE OR REPLACE VIEW tests.filing_reconciliation AS
WITH own_10k AS (
    SELECT f.cik, m.line_item, v.value_date, v.value
    FROM staging.financial_values AS v
    JOIN staging.filings AS f
        ON v.adsh = f.adsh
       AND v.value_date = f.period_end
    JOIN seeds.tag_mapping AS m
        ON v.tag = m.tag
       AND v.duration_quarters = m.duration_quarters
    WHERE f.form = '10-K'
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY f.cik, m.line_item, v.value_date
        ORDER BY m.priority
    ) = 1
)

SELECT
    k.ticker,
    k.fiscal_year,
    l.line_item,
    o.value AS own_10k_value,
    l.value AS used_value,
    round(l.value / o.value - 1, 4) AS difference,
    l.source_tag,
    l.source_adsh
FROM marts.working_capital_kpis AS k
JOIN intermediate.line_items AS l
    ON l.cik = k.cik
   AND l.value_date = k.period_end
LEFT JOIN own_10k AS o
    ON o.cik = l.cik
   AND o.line_item = l.line_item
   AND o.value_date = l.value_date;
