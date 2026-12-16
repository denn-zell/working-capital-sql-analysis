-- Staging: consolidated USD values from the filings in staging.filings.
-- Segment breakdowns, co-registrants and rows without a value are dropped.

CREATE OR REPLACE TABLE staging.financial_values AS
SELECT
    n.adsh,
    n.tag,
    n.version AS tag_version,
    strptime(n.ddate, '%Y%m%d')::DATE AS value_date,
    CAST(n.qtrs AS INTEGER) AS duration_quarters,
    CAST(n.value AS DECIMAL(28, 4)) AS value
FROM raw.num AS n
WHERE n.adsh IN (SELECT adsh FROM staging.filings)
  AND n.segments IS NULL
  AND n.coreg IS NULL
  AND n.uom = 'USD'
  AND n.value IS NOT NULL;