-- Retail Sales Analytics | MySQL 8+
-- Import the CSV into a table named retail_sales_raw before running this script.
-- Keep the raw table unchanged. This script creates a typed analysis table.

-- 1) Row count and distinct orders (order lines are not the same as orders).
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT `Order ID`) AS distinct_orders,
       COUNT(DISTINCT `Customer ID`) AS distinct_customers
FROM retail_sales_raw;

-- 2) Missing or blank values in key columns.
SELECT
  SUM(`Order ID` IS NULL OR TRIM(`Order ID`) = '') AS missing_order_id,
  SUM(`Order Date` IS NULL OR TRIM(`Order Date`) = '') AS missing_order_date,
  SUM(`Customer ID` IS NULL OR TRIM(`Customer ID`) = '') AS missing_customer_id,
  SUM(`Category` IS NULL OR TRIM(`Category`) = '') AS missing_category,
  SUM(`Sales` IS NULL) AS missing_sales,
  SUM(`Profit` IS NULL) AS missing_profit
FROM retail_sales_raw;

-- 3) Exact duplicate check at the available business-column grain.
-- Repeated Order IDs alone are expected because one order can contain multiple items.
SELECT `Order ID`, `Product ID`, `Order Date`, `Sales`, `Quantity`, `Discount`, `Profit`,
       COUNT(*) AS duplicate_count
FROM retail_sales_raw
GROUP BY `Order ID`, `Product ID`, `Order Date`, `Sales`, `Quantity`, `Discount`, `Profit`
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- 4) Impossible/suspicious values before conversion.
SELECT
  SUM(STR_TO_DATE(`Ship Date`, '%Y-%m-%d') < STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS ship_before_order,
  SUM(CAST(`Quantity` AS SIGNED) < 0) AS negative_quantity,
  SUM(CAST(`Discount` AS DECIMAL(10,4)) < 0 OR CAST(`Discount` AS DECIMAL(10,4)) > 1) AS discount_out_of_range,
  SUM(CAST(`Sales` AS DECIMAL(12,2)) < 0) AS negative_sales
FROM retail_sales_raw;

-- 5) Create a typed table. Adjust date format if your CSV uses MM/DD/YYYY.
DROP TABLE IF EXISTS retail_sales;
CREATE TABLE retail_sales AS
SELECT
  CAST(`Row ID` AS UNSIGNED) AS row_id,
  TRIM(`Order ID`) AS order_id,
  STR_TO_DATE(`Order Date`, '%Y-%m-%d') AS order_date,
  STR_TO_DATE(`Ship Date`, '%Y-%m-%d') AS ship_date,
  TRIM(`Ship Mode`) AS ship_mode,
  TRIM(`Customer ID`) AS customer_id,
  TRIM(`Customer Name`) AS customer_name,
  TRIM(`Segment`) AS segment,
  TRIM(`Country`) AS country,
  TRIM(`City`) AS city,
  TRIM(`State`) AS state,
  TRIM(`Region`) AS region,
  TRIM(`Product ID`) AS product_id,
  TRIM(`Category`) AS category,
  TRIM(`Sub-Category`) AS sub_category,
  TRIM(`Product Name`) AS product_name,
  CAST(`Sales` AS DECIMAL(12,2)) AS sales,
  CAST(`Quantity` AS SIGNED) AS quantity,
  CAST(`Discount` AS DECIMAL(8,4)) AS discount,
  CAST(`Profit` AS DECIMAL(12,2)) AS profit
FROM retail_sales_raw;

-- 6) Verify the typed table and review invalid rows; do not silently delete losses.
SELECT COUNT(*) AS typed_rows,
       SUM(order_date IS NULL) AS invalid_order_dates,
       SUM(ship_date IS NULL) AS invalid_ship_dates
FROM retail_sales;

SELECT *
FROM retail_sales
WHERE order_date IS NULL
   OR ship_date IS NULL
   OR ship_date < order_date
   OR quantity < 0
   OR discount < 0 OR discount > 1
ORDER BY order_id;
