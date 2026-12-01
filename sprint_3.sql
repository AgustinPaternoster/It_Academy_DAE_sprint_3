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

--Ejercico 4

CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native` AS
SELECT * FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw`;

SELECT id FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw`

SELECT id FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native`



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
  CAST(TRIM(REPLACE(p.price, '$', '')) AS FLOAT64) AS price,
  p.colour,
  p.weight,
  CAST(TRIM(REPLACE(p.warehouse_id,'WH-', '')) AS INT64) AS warehouse_id,
  p.category,
  p.brand,
  CAST(TRIM(REPLACE(p.cost, '$', '')) AS FLOAT64) AS cost,
  PARSE_DATE('%Y-%m-%d', p.launch_date) AS launch_date
FROM `sprint3-analytics-agustinp.sprint3_bronze.products_raw` AS p

-- Ejercicio 2


CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_silver.transactions_clean` AS
SELECT 
  t.id AS transaction_id,
  t.card_id,
  t.business_id,
  SAFE_CAST(t.timestamp AS TIMESTAMP) AS timestamp,
  IFNULL(SAFE_CAST(t.amount AS FLOAT64),0) AS amount,
  t.declined,
  ARRAY(
    SELECT 
      IFNULL(SAFE_CAST(product_id AS INT64),0) 
      FROM UNNEST(SPLIT( TRIM(t.product_ids,','),',')) AS product_id) AS product_ids,
  t.user_id,
  IFNULL(SAFE_CAST(t.lat AS FLOAT64),0) AS lat,
  IFNULL(SAFE_CAST(t.longitude AS FLOAT64),0) AS longitude
FROM `sprint3-analytics-agustinp.sprint3_bronze.transactions_raw_native` AS t


-- Ejercicio 3
CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_silver.users_combined` AS
SELECT au.id AS user_id, au.name, au.surname, au.phone, au.email, au.birth_date ,au.country, au.city,
au.postal_code, au.address, 'america' AS continent
FROM `sprint3-analytics-agustinp.sprint3_bronze.american_user_raw`  AS au
UNION ALL
SELECT eu.id AS user_id, eu.name, eu.surname, eu.phone, eu.email, eu.birth_date ,eu.country, eu.city,
eu.postal_code, eu.address, 'europe' AS continent
FROM `sprint3-analytics-agustinp.sprint3_bronze.european_user_raw`  AS eu


-- Ejercicio 4
CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_silver.companies_clean` AS
SELECT *
FROM `sprint3-analytics-agustinp.sprint3_bronze.companies_raw`;

CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_silver.credit_card_clean` AS
SELECT *
FROM `sprint3-analytics-agustinp.sprint3_bronze.credit_card_raw`




-- ******************
-- ****  NIVEL 3 ****
-- ******************

-- Ejercicio 1

CREATE OR REPLACE VIEW `sprint3-analytics-agustinp.sprint3_gold.v_marketing_kpis` AS
SELECT 
  c.company_name, 
  c.phone, 
  c.country,
  ROUND(AVG(t.amount),2) AS avg_amount,
  IF(AVG(t.amount)> 260 , "Premium", "Standard") AS client_tier
FROM `sprint3-analytics-agustinp.sprint3_silver.companies_clean` AS c
INNER JOIN `sprint3-analytics-agustinp.sprint3_silver.transactions_clean` AS t
ON c.company_id = t.business_id
GROUP BY c.company_name, c.phone,c.country

SELECT *
FROM `sprint3-analytics-agustinp.sprint3_gold.v_marketing_kpis` AS v
ORDER BY v.client_tier ASC , v.avg_amount DESC

-ejercicio 2
CREATE OR REPLACE TABLE `sprint3-analytics-agustinp.sprint3_gold.product_sales_ranking` AS
WITH product_sales AS (SELECT 
  product_id , 
  1 AS unit_sales
  FROM `sprint3-analytics-agustinp.sprint3_silver.transactions_clean` AS t
  CROSS JOIN UNNEST(t.product_ids) AS product_id)
SELECT p.product_id, p.name, p.price, p.colour, SUM(s.unit_sales) AS total_transactions
FROM `sprint3-analytics-agustinp.sprint3_silver.products_clean` AS p
LEFT JOIN product_sales AS s
USING(product_id)
GROUP BY p.product_id, p.name, p.price, p.colour

-- ejercico 3

SELECT *
FROM `sprint3-analytics-agustinp.sprint3_gold.product_sales_ranking`
ORDER BY total_transactions DESC