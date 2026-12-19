-- Intermediate: values that were later restated by more than 5%.
-- Only the tags that intermediate.line_items actually uses are checked. Such
-- restatements usually come from a change in scope (acquisition, spin-off) or in
-- accounting rules. The KPIs use the most recent figure; marts flags the
-- company-years whose inputs were affected.

CREATE OR REPLACE TABLE intermediate.restated_values AS
WITH reported_values AS (
    SELECT
        f.cik,
        m.line_item,
        v.tag,
        v.value_date,
        v.value
    FROM staging.financial_values AS v
    JOIN staging.filings AS f
        ON v.adsh = f.adsh
    JOIN seeds.tag_mapping AS m
        ON v.tag = m.tag
       AND v.duration_quarters = m.duration_quarters
)

SELECT
    r.cik,
    r.line_item,
    r.tag,
    r.value_date,
    min(r.value) AS min_reported,
    max(r.value) AS max_reported,
    round(max(r.value) / min(r.value) - 1, 4) AS max_difference
FROM reported_values AS r
JOIN intermediate.line_items AS l
    ON l.cik = r.cik
   AND l.line_item = r.line_item
   AND l.value_date = r.value_date
   AND l.source_tag = r.tag
GROUP BY r.cik, r.line_item, r.tag, r.value_date
HAVING min(r.value) > 0
   AND max(r.value) / min(r.value) - 1 > 0.05;
