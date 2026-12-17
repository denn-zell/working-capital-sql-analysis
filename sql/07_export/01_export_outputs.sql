-- Export: writes the final tables and analyses to output/ as CSV files.
-- These small files are committed, so the results (and the Power BI dashboard)
-- can be used without running the pipeline.

COPY (SELECT * FROM marts.working_capital_kpis ORDER BY ticker, fiscal_year)
    TO 'output/working_capital_kpis.csv' (HEADER);

COPY (SELECT * FROM analysis.industry_benchmarks ORDER BY ticker, fiscal_year)
    TO 'output/industry_benchmarks.csv' (HEADER);

COPY (SELECT * FROM analysis.ccc_trend ORDER BY ticker, fiscal_year)
    TO 'output/ccc_trend.csv' (HEADER);

COPY (SELECT * FROM analysis.ccc_drivers ORDER BY ticker, fiscal_year)
    TO 'output/ccc_drivers.csv' (HEADER);

COPY (SELECT * FROM analysis.cash_release_scenario ORDER BY ticker)
    TO 'output/cash_release_scenario.csv' (HEADER);