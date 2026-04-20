create database interviewpractice;

use interviewpractice;
----------------------------------------------------------------------------------
-- STEP1:  CREATE TABLE STRUCTURE :
CREATE TABLE retail_transactions_dataset (
    transaction_id        INT PRIMARY KEY,
    date                  DATE,
    customer_name         VARCHAR(100),
    product               VARCHAR(100),
    total_items           INT,
    total_cost            DECIMAL(10,2),
    payment_method        VARCHAR(50),
    city                  VARCHAR(50),
    store_type            VARCHAR(50),
    discount_applied      VARCHAR(10),
    customer_category     VARCHAR(50),
    season                VARCHAR(20),
    promotion             VARCHAR(50)
);

-- STEP2: IMPORT CSV FILE.
SELECT * FROM retail_transactions_dataset;

-- Part 1: Basic LEVEL Analysis Question:
-----------------------------------------------------------------------------------
-- 1. FIND Total number of transactions;
SELECT 
      COUNT(*) AS Total_transaction 
FROM retail_transactions_dataset;

--  2. FIND Total number of transactions; IS NOT NULL.
SELECT 
      COUNT(transaction_ID) AS Total_transaction 
FROM retail_transactions_dataset;

-- 3. Show all unique cities.
SELECT DISTINCT CITY FROM retail_transactions_dataset;

-- 4. Show Total revenue generated.
SELECT 
     ROUND(SUM(Total_Cost),2) AS Total_Revenue
FROM retail_transactions_dataset;

-- 5. FIND Number of transactions per payment method.
SELECT 
      Payment_Method, COUNT(*) AS Number_of_Transaction
FROM retail_transactions_dataset
GROUP BY Payment_Method;

-- 6. FIND Top 5 most sold products (by quantity).
SELECT 
      Product, SUM(Total_Items) AS Total_Sold_Product
FROM retail_transactions_dataset
GROUP BY Product 
ORDER BY  Total_Sold_Product DESC
LIMIT 5;

-- 7. Find Transactions where discount was applied
SELECT * FROM retail_transactions_dataset 
WHERE Discount_Applied = 'True';

-- 8. Find Average order value.
SELECT 
Round(AVG(Total_Cost),2) As Average_order_Value 
FROM retail_transactions_dataset;

-- 9. Find Total Transactions in a each city.
SELECT 
      City, ROUND(SUM(Total_Cost),2) As Total_transaction
FROM retail_transactions_dataset
GROUP BY City;

-- Part 2: INTERMEDIATE LEVEL Analysis Question:
-------------------------------------------------------------------------------
-- 10. Find Revenue by city.
SELECT 
      City, ROUND(SUM(Total_Cost),2) As Total_transaction
FROM retail_transactions_dataset
GROUP BY City;

-- 11. Find Monthly sales trend.
SELECT 
      Month(Date) As Months,
      ROUND(SUM(Total_Cost),0) As Sales_trend
FROM retail_transactions_dataset
GROUP BY Months
ORDER BY 1 ASC;

-- 12. find Top 3 customers by spending.
SELECT 
     Customer_Name,
     SUM(Total_Items) As Spending
FROM retail_transactions_dataset
GROUP BY Customer_Name
ORDER BY Spending DESC
LIMIT 3;

-- 13. FIND Revenue by store type.
SELECT
     Store_Type,
     SUM(Total_Items) As Revenue
FROM retail_transactions_dataset
GROUP BY Store_Type;

-- 14. SHOW Count of transactions by season.
SELECT 
      Season,
      COUNT(*) AS Transactions
FROM retail_transactions_dataset
GROUP BY Season;

-- 15. Show Average items per transaction.
SELECT 
     ROUND(AVG(Total_Items),0) As avg_Items
FROM retail_transactions_dataset;

-- 16. Find highest single transaction.
SELECT * FROM retail_transactions_dataset
ORDER BY Total_Cost DESC LIMIT 1;

-- 17. Show Customers with more than 5 purchases.
SELECT 
	  Customer_Name, COUNT(*) AS Total_Purchases
FROM retail_transactions_dataset
GROUP BY Customer_Name
Having COUNT(*) > 5
ORDER BY 1 ASC;

-- 18. SHOW Revenue with vs without discount.
SELECT Discount_Applied ,
       ROUND(SUM(Total_Cost),2) AS Revenue 
FROM retail_transactions_dataset
GROUP BY Discount_Applied;

-- PART 3: ADVANCED LEVEL (18–25)
-------------------------------------------------------------------------
-- 19. Provide Rank customers by total spending.
SELECT
      Customer_Name,
      ROUND(SUM(Total_Cost),0) As Total_Spent,
      RANK() OVER(ORDER BY SUM(total_cost) DESC) AS RAK
FROM retail_transactions_dataset
GROUP BY Customer_Name;

-- 20. Find Running total of revenue by date.
WITH daily_revenue AS (
    SELECT 
        Date, SUM(Total_Cost) AS Total_Revenue
    FROM retail_transactions_dataset
    GROUP BY Date
)
SELECT 
    Date, Total_Revenue,
    SUM(Total_Revenue) OVER (ORDER BY Date) AS Running_Total_Revenue
FROM daily_revenue
ORDER BY Date;

-- 21. Find repeat customers.
SELECT customer_name
FROM retail_transactions_dataset
GROUP BY customer_name
HAVING COUNT(DISTINCT transaction_id) > 1;

-- 22. Find Highest selling product per city.
WITH HIGHEST_SELLING_PRODUCT AS(
SELECT 
      Product, city,
      SUM(Total_Cost) AS Total_Selling,
	 RANK() OVER(PARTITION BY City ORDER BY  SUM(Total_Cost) DESC) AS RNK
FROM retail_transactions_dataset
GROUP BY Product, City)
SELECT * FROM HIGHEST_SELLING_PRODUCT
WHERE RNK =1 ;

-- 23. Calculate Percentage contribution of each city to total revenue.
SELECT city,
       round(SUM(total_cost),2) AS revenue,
       ROUND(100 * SUM(total_cost) / SUM(SUM(total_cost)) OVER (), 2) AS percentage
FROM retail_transactions_dataset
GROUP BY city;

-- 24. Identify peak sales day.
SELECT date, SUM(total_cost) AS revenue
FROM retail_transactions_dataset
GROUP BY date
ORDER BY revenue DESC
LIMIT 1;

-- 25. Find customers who only buy during promotions.
SELECT customer_name
FROM retail_transactions_dataset
GROUP BY customer_name, Promotion
HAVING COUNT(*) = SUM(CASE WHEN promotion IS NOT NULL THEN 1 ELSE 0 END);

-- 26. Cohort analysis (first purchase month vs revenue).
SELECT 
    customer_name,
    MIN(DATE_FORMAT(date, '%Y-%m-01')) AS first_purchase_month,
    SUM(total_cost) AS total_spent
FROM retail_transactions_dataset
GROUP BY customer_name;

-- 27. Top Performing Store Type per City.
SELECT city, store_type, revenue
FROM (
    SELECT city, store_type,
           Round(SUM(total_cost),0) AS revenue,
           RANK() OVER (PARTITION BY city ORDER BY SUM(total_cost) DESC) rnk
    FROM retail_transactions_dataset
    GROUP BY city, store_type
) t
WHERE rnk = 1;

-- 28. Find Seasonal Product Demand.
WITH product_sales AS (
    SELECT 
        season, product,
        SUM(total_items) AS total_sold,
        RANK() OVER (PARTITION BY season ORDER BY SUM(total_items) DESC) AS rnk
    FROM retail_transactions_dataset
    GROUP BY season, product
)
SELECT 
    season, product, total_sold
FROM product_sales
WHERE rnk = 1;

-- 29. Customer Segmentation (Spending Buckets).
SELECT customer_name,
       SUM(total_cost) AS total_spent,
       CASE 
           WHEN SUM(total_cost) > 100 THEN 'High Value'
           WHEN SUM(total_cost) BETWEEN 50 AND 100 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS segment
FROM retail_transactions_dataset
GROUP BY customer_name;

--------------------------------------------------------------------------------------------------------------------------

SELECT * FROM retail_transactions_dataset;


