-- Intermediate: one value per company, line item and date.
-- 1. Keep only the tags listed in seeds.tag_mapping.
-- 2. Every 10-K repeats prior-year figures, so the same value can appear in
--    several filings. The most recently accepted filing wins.
-- 3. If this filing reports several mapped tags for one line item, the tag with
--    the lowest priority number wins.
-- The filing comes before the tag: companies that restated prior years for ASC 606
-- often changed the revenue tag too, and the old tag still holds the old amount.

CREATE SCHEMA IF NOT EXISTS intermediate;

CREATE OR REPLACE TABLE intermediate.line_items AS
WITH mapped_values AS (
    SELECT
        f.cik,
        f.ticker,
        m.line_item,
        m.priority,
        v.tag,
        v.value_date,
        v.value,
        f.adsh,
        f.accepted_at
    FROM staging.financial_values AS v
    JOIN staging.filings AS f
        ON v.adsh = f.adsh
    JOIN seeds.tag_mapping AS m
        ON v.tag = m.tag
       AND v.duration_quarters = m.duration_quarters
)

SELECT
    cik,
    ticker,
    line_item,
    value_date,
    value,
    tag AS source_tag,
    adsh AS source_adsh
FROM mapped_values
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY cik, line_item, value_date
    ORDER BY accepted_at DESC, priority
) = 1;
