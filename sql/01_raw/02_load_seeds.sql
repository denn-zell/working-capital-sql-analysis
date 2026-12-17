-- Seeds: small reference tables maintained by hand in seeds/.
-- companies.csv controls which companies the pipeline analyzes,
-- tag_mapping.csv maps XBRL tags to the line items used in the KPIs.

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

CREATE OR REPLACE TABLE seeds.tag_mapping AS
SELECT *
FROM read_csv(
    'seeds/tag_mapping.csv',
    header = true,
    columns = {
        'line_item': 'VARCHAR',
        'tag': 'VARCHAR',
        'duration_quarters': 'INTEGER',
        'priority': 'INTEGER'
    }
);
