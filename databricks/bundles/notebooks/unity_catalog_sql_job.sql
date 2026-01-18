-- Create schema
CREATE SCHEMA IF NOT EXISTS mycompany_dev_dbw.stormwind;

-- Use the external location created by Terraform
-- The external location name will be: mycompany-dev-external-location
CREATE TABLE IF NOT EXISTS mycompany_dev_dbw.stormwind.arthas (
  customer_id INT,   
  name STRING,       
  email STRING,      
  age INT,           
  country STRING     
) USING DELTA
LOCATION 'abfss://mycompany-dev-container@mycompanydevstorage.dfs.core.windows.net/tables/arthas';

-- Load example data using the external location path
INSERT INTO mycompany_dev_dbw.stormwind.arthas
SELECT * FROM (
  SELECT 
    CAST(customer_id AS INT) as customer_id,
    name,
    email,
    CAST(age AS INT) as age,
    country
  FROM read_files(
    'abfss://mycompany-dev-container@mycompanydevstorage.dfs.core.windows.net/source/input.csv',
    format => 'csv',
    header => 'true'
  )
) WHERE NOT EXISTS (SELECT 1 FROM mycompany_dev_dbw.stormwind.arthas LIMIT 1);

CREATE OR REPLACE TABLE mycompany_dev_dbw.stormwind.lichking AS
SELECT 
  country,
  COUNT(*) as customer_count,
  ROUND(AVG(age), 1) as avg_age,
  MIN(age) as min_age,
  MAX(age) as max_age,
  ROUND(STDDEV(age), 1) as age_stddev,
  
  SUM(CASE WHEN age < 30 THEN 1 ELSE 0 END) as under_30_count,
  SUM(CASE WHEN age >= 30 AND age < 50 THEN 1 ELSE 0 END) as age_30_49_count,
  SUM(CASE WHEN age >= 50 AND age < 70 THEN 1 ELSE 0 END) as age_50_69_count,
  SUM(CASE WHEN age >= 70 THEN 1 ELSE 0 END) as age_70_plus_count,

  COUNT(DISTINCT SUBSTRING(email, POSITION('@' IN email) + 1)) as unique_email_domains,

  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as country_percentage,
  
  current_timestamp() as analysis_timestamp
FROM mycompany_dev_dbw.stormwind.arthas
GROUP BY country
ORDER BY customer_count DESC;
