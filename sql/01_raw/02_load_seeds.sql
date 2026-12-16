-- Seeds: small reference tables maintained by hand in seeds/.
-- companies.csv controls which companies the pipeline analyses.

CREATE SCHEMA IF NOT EXISTS seeds;

CREATE OR REPLACE TABLE seeds.companies AS
SELECT *
FROM read_csv(
    'seeds/companies.csv',
    header = true,
    columns = {
        'cik': 'INTEGER',
        'ticker': 'VARCHAR',
        'company_name': 'VARCHAR',
        'industry': 'VARCHAR'
    }
);