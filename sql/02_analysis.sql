-- Retail Sales Analytics | 10 business questions
-- Run after sql/01_clean.sql. MySQL 8+ required.

-- Q1. What are total sales, profit, and overall profit margin?
SELECT ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS profit_margin_pct
FROM retail_sales;

-- Q2. Which category/sub-category combinations drive sales and profit?
SELECT category, sub_category,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit,
       ROUND(100 * SUM(profit) / NULLIF(SUM(sales), 0), 2) AS margin_pct
FROM retail_sales
GROUP BY category, sub_category
ORDER BY profit DESC;

-- Q3. What is the monthly sales and profit trend?
SELECT YEAR(order_date) AS order_year,
       MONTH(order_date) AS order_month,
       DATE_FORMAT(order_date, '%Y-%m') AS year_month,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit
FROM retail_sales
GROUP BY YEAR(order_date), MONTH(order_date), DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_year, order_month;

-- Q4. What is year-over-year growth for each calendar month?
WITH monthly AS (
  SELECT YEAR(order_date) AS yr, MONTH(order_date) AS mn,
         SUM(sales) AS sales
  FROM retail_sales
  GROUP BY YEAR(order_date), MONTH(order_date)
),
with_prior AS (
  SELECT yr, mn, sales,
         LAG(sales) OVER (PARTITION BY mn ORDER BY yr) AS prior_year_sales
  FROM monthly
)
SELECT yr, mn, ROUND(sales, 2) AS sales,
       ROUND(prior_year_sales, 2) AS prior_year_sales,
       ROUND(100 * (sales - prior_year_sales) / NULLIF(prior_year_sales, 0), 2) AS yoy_growth_pct
FROM with_prior
ORDER BY yr, mn;

-- Q5. Who are the top 10 customers, and what share of total revenue do they represent?
WITH customer_sales AS (
  SELECT customer_id, customer_name, SUM(sales) AS sales
  FROM retail_sales
  GROUP BY customer_id, customer_name
),
ranked AS (
  SELECT customer_id, customer_name, sales,
         SUM(sales) OVER () AS all_customer_sales,
         DENSE_RANK() OVER (ORDER BY sales DESC) AS revenue_rank
  FROM customer_sales
)
SELECT customer_id, customer_name, ROUND(sales, 2) AS sales,
       ROUND(100 * sales / NULLIF(all_customer_sales, 0), 2) AS revenue_share_pct,
       revenue_rank
FROM ranked
WHERE revenue_rank <= 10
ORDER BY revenue_rank;

-- Q6. Rank products within each category by profit.
WITH product_profit AS (
  SELECT category, product_id, product_name, SUM(profit) AS profit
  FROM retail_sales
  GROUP BY category, product_id, product_name
)
SELECT category, product_id, product_name, ROUND(profit, 2) AS profit,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY profit DESC) AS category_profit_rank
FROM product_profit
ORDER BY category, category_profit_rank;

-- Q7. Which sub-categories lose money, and what is their average discount?
SELECT category, sub_category,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(AVG(discount), 3) AS avg_discount,
       COUNT(*) AS order_lines
FROM retail_sales
GROUP BY category, sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit;

-- Q8. How does profit vary by region and shipping mode?
SELECT region, ship_mode,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit,
       COUNT(DISTINCT order_id) AS orders
FROM retail_sales
GROUP BY region, ship_mode
ORDER BY region, profit DESC;

-- Q9. How many customers are one-time vs repeat buyers?
WITH customer_orders AS (
  SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
  FROM retail_sales
  GROUP BY customer_id
)
SELECT CASE WHEN order_count = 1 THEN 'One-time'
            ELSE 'Repeat' END AS customer_type,
       COUNT(*) AS customers,
       SUM(order_count) AS total_orders
FROM customer_orders
GROUP BY CASE WHEN order_count = 1 THEN 'One-time' ELSE 'Repeat' END;

-- Q10. Create a monthly summary view for Power BI.
CREATE OR REPLACE VIEW vw_monthly_summary AS
SELECT DATE_FORMAT(order_date, '%Y-%m-01') AS month_start,
       YEAR(order_date) AS order_year,
       MONTH(order_date) AS order_month,
       region, category,
       SUM(sales) AS total_sales,
       SUM(profit) AS total_profit,
       SUM(quantity) AS units_sold,
       COUNT(DISTINCT order_id) AS total_orders
FROM retail_sales
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01'),
         YEAR(order_date), MONTH(order_date), region, category;
