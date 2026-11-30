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


-- Ejercicio 5

SELECT 
  DATE(t.timestamp) AS fecha, 
  ROUND(SUM(t.amount),2),
  RANK() OVER (ORDER BY SUM(t.amount) DESC) AS ranking
FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native` AS t
WHERE EXTRACT(YEAR from t.timestamp) = 2021
GROUP BY fecha
QUALIFY ranking < 6
ORDER BY ranking ASC

-- Ejercicio 6

SELECT c.company_name, c.country, t.timestamp,
FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native` as t
INNER JOIN `sprint3-analytics-agustinp.sprint3_bronze.companies_raw` as c
ON t.business_id = c.company_id
WHERE (t.amount BETWEEN 100 AND 200) AND DATE(t.timestamp) IN ('2015-04-29','2018-07-20', '2024-03-13')


-- ******************
-- ****  NIVEL 2 ****
-- ******************

-- Ejercicio 1


CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_silver.products_clean` AS
SELECT 
  p.id AS product_id, 
  p.product_name AS name,
  REPLACE(p.price, '$', ""),
   
FROM `sprint3-analytics-agustinp.sprint3_bronze.products_raw` AS p
