-- ******************
-- ****  NIVEL 1 ****
-- ******************

-- EJERCICIO 2

CREATE OR REPLACE EXTERNAL TABLE `sprint3-analytics-agustinp.sprint3_bronze.transactions`
OPTIONS(
  format = 'CSV',
  URIS = ['gs://bootcamp-data-analytics-public/ERP/transactions.csv'],
  field_delimiter= ';',
  skip_leading_rows=1
)

CREATE OR REPLACE EXTERNAL TABLE `sprint3-analytics-agustinp.sprint3_bronze.companies_raw`
(company_id STRING,
company_name STRING,
phone STRING,
email STRING,
country STRING,
website STRING)
OPTIONS(
  format = 'CSV',
  URIS = ['gs://bootcamp-data-analytics-public/ERP/companies.csv'],
  skip_leading_rows=1
)

CREATE OR REPLACE EXTERNAL TABLE `sprint3-analytics-agustinp.sprint3_bronze.american_user_raw`
OPTIONS(
  format = 'CSV',
  URIS = ['gs://bootcamp-data-analytics-public/CRM/american_users.csv'],
  skip_leading_rows=1
)

CREATE OR REPLACE EXTERNAL TABLE `sprint3-analytics-agustinp.sprint3_bronze.european_user_raw`
OPTIONS(
  format = 'CSV',
  URIS = ['gs://bootcamp-data-analytics-public/CRM/european_users.csv'],
  skip_leading_rows=1
)

CREATE OR REPLACE EXTERNAL TABLE `sprint3-analytics-agustinp.sprint3_bronze.credit_card_raw`
OPTIONS(
  format = 'CSV',
  URIS = ['gs://bootcamp-data-analytics-public/CRM/credit_cards.csv'],
  skip_leading_rows=1
)

-- EJERCICIO 3

CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native` AS
SELECT * FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw`;

