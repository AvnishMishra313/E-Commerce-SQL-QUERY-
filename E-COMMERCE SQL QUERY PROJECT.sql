CREATE TABLE Data (
    customer_id INT,
    purchase_date DATE,
    product_category VARCHAR(100),
    product_price NUMERIC(10,2),
    quantity INT,
    total_purchase_amount NUMERIC(10,2),
    payment_method VARCHAR(50),
    customer_age INT,
    returns VARCHAR(10),
    customer_name VARCHAR(100),
    age INT,
    gender VARCHAR(20),
    churn VARCHAR(10)
);

-- TOTAL SALES
SELECT 
SUM(total_purchase_amount) AS TOTAL_REVENUE
FROM customers

-- TOTAL CUSTOMERS
SELECT 
COUNT(DISTINCT customer_id) AS TOTAL_CUSTOMERS
FROM customers

-- CHURN CUSTOMERS
SELECT
COUNT(*) AS CHURN_CUSTOMERS
FROM customers
WHERE churn = 1 ;

-- CHURN CUSTOMERS PCT
SELECT 
100*SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END ) /COUNT(*) AS CHURN_PCT
FROM customers;

-- SALES BY CATEGORY
SELECT product_category,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM customers
GROUP BY 1
ORDER BY 2 DESC;

-- SALES BY GENDER 

SELECT gender,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM customers
GROUP BY 1
ORDER BY 2 DESC;


-- PAYMENT_METHOD_ANALYSIS
SELECT payment_method,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM customers
GROUP BY 1
ORDER BY 2 DESC;

-- RETURN ANALYSIS

SELECT 
returns,
COUNT(*) AS ORDERS,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM customers
GROUP BY 1;

-- TOP 10 CUSTOMERS

select customer_id,
customer_name,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
from customers
GROUP BY 1,2
ORDER BY 3 DESC
LIMIT 10;

-- MONTHLY SALES
SELECT EXTRACT(MONTH FROM purchase_date) AS MONTHS ,
ROUND(SUM(total_purchase_amount)) AS MONTHLY_SALES 
FROM customers
GROUP BY 1
ORDER BY 1

-- SALES TREND
SELECT purchase_date ,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM  customers
GROUP BY 1
ORDER BY 1,2

-- AGE GROUP ANALYSIS
SELECT 
CASE
WHEN age<25 THEN '18-24'
WHEN age<35 THEN '25-34'
WHEN age<45 THEN '35-44'
WHEN age<55 THEN '45-54'
WHEN age<65 THEN '55-64'
ELSE '65+'
END AS AGE_GROUP,
ROUND(SUM(total_purchase_amount)) AS TOTAL_SALES 
FROM customers
GROUP BY AGE_GROUP;

-- HIGHEST SALES BY  PRODUCT CATEGORY
SELECT product_category,
SUM(total_purchase_amount) AS TOTAL_SALES
FROM customers
GROUP BY 1
ORDER BY 2 DESC
LIMIT 1;

-- TOP CUSTOMER BY SALES
SELECT customer_id,
customer_name,
SUM(total_purchase_amount) AS TOTAL_SALES
FROM customers
GROUP BY 1,2
ORDER BY 3 DESC 
LIMIT 1;


-- REVENUE TREND ANALYSIS 

WITH REVENUE AS (
SELECT EXTRACT (MONTH FROM purchase_date) AS MONTHS ,
SUM(total_purchase_amount) AS TOTAL_SALES
FROM customers
GROUP BY MONTHS
)
SELECT *,
CASE
WHEN TOTAL_SALES > LAG(TOTAL_SALES) OVER (ORDER  BY MONTHS )
THEN 'INCREASE'
ELSE 'DESCREASE'
END AS TRENDS
FROM REVENUE


-- MONTHLY ACTIVE CUSTOMERS
SELECT EXTRACT(MONTH FROM purchase_date) AS MONTHS,
COUNT(DISTINCT customer_id)
FROM customers
GROUP BY MONTHS
ORDER BY MONTHS;

-- AVERAGE ORDER VALUE 
SELECT ROUND(SUM(total_purchase_amount) /
COUNT(customer_id),2) AS AVG_ORDER_VALUE
FROM customers

-- RUNNING REVENUE 

WITH REVENUE AS (
SELECT 
purchase_date,
SUM(total_purchase_amount) as revenue 
FROM customers
GROUP BY purchase_date
),
RUNNING_REVENUE AS (
SELECT purchase_date,
sum(revenue)  OVER (ORDER BY purchase_date) AS RUNNING_REVENUE
FROM REVENUE)
SELECT * FROM RUNNING_REVENUE


-- AVERAGE PRODUCT CATEGORY PRICE  SE MEHNGA PRICE


WITH REVENUE AS(
SELECT product_category,
total_purchase_amount as price
from customers
)
select * from (
SELECT *,
AVG(price) over (partition by product_category) as average_price 
from REVENUE )t
where price > average_price

-- Consecutive 3 Months Revenue Growth 
WITH MONTHLY_REVENUE AS(
SELECT 
EXTRACT(YEAR FROM purchase_date) as yr,
EXTRACT(MONTH FROM purchase_date) as mn,
SUM(total_purchase_amount) AS MONTHLY_REVENUE 
FROM customers
GROUP BY 1,2
)
SELECT * FROM
(
SELECT *,
LAG(MONTHLY_REVENUE,1) OVER (ORDER BY yr,mn) as Previous_Revenue,
LAG(MONTHLY_REVENUE, 2) OVER (ORDER BY yr,mn) as Previous_Revenue_2
FROM MONTHLY_REVENUE
)T
WHERE MONTHLY_REVENUE >Previous_Revenue AND
Previous_Revenue >Previous_Revenue_2

-- top 10% Customers
WITH Customer_sale as (
SELECT customer_id,
customer_name,
SUM(total_purchase_amount) as sales
from 
customers
GROUP BY 1,2
),
RANKED AS  (

SELECT *,
NTILE(10) OVER (ORDER BY sales desc ) as decile
from Customer_sale
)
select customer_id,
customer_name,sales
from RANKED
where decile = 1;






