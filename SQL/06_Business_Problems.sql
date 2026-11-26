
-- ==========================================================
-- 06. BUSINESS PROBLEMS
-- ==========================================================

-- Section A: Filtering & Row-Level Business Questions
-- --------------------------------------------------------
--Business Requirement 1
--The Sales Manager wants to know:
--How many orders resulted in a loss?

USE E_COMMERCE_PROJECT;

SELECT COUNT(*) FROM Sample_Superstore
WHERE PROFIT <= 0;

--Business Requirement 2
--Finance wants to know:
--How many orders were sold without any discount?

SELECT COUNT(*) FROM Sample_Superstore
WHERE Discount <= 0;

--Business Requirement 3
--Management wants to know:
--How many products were sold in the Technology category?

SELECT COUNT(*) FROM Sample_Superstore
WHERE Category = 'TECHNOLOGY' AND Quantity > 0;

SELECT CATEGORY, SUM(QUANTITY) AS 'PRODUCT SOLD' FROM Sample_Superstore
WHERE CATEGORY = 'TECHNOLOGY' AND QUANTITY > 0
GROUP BY CATEGORY;

--Business Requirement 4
--Which region has the highest number of orders?

SELECT  TOP 1 REGION, COUNT(DISTINCT ORDER_ID) AS 'TOTAL ORDERS' FROM Sample_Superstore
GROUP BY REGION
ORDER BY COUNT(DISTINCT ORDER_ID) DESC;

SELECT TOP 5 * FROM Sample_Superstore;

--Business Requirement 5 ⭐
--This one is slightly harder.
--Which customer placed the maximum number of orders?

SELECT TOP 1 Customer_ID, COUNT(ORDER_ID) AS 'TOTAL NO OF ORDERS' FROM Sample_Superstore
GROUP BY Customer_ID
ORDER BY COUNT(ORDER_ID) DESC ;

--Task 1
--Sales team says:
--Show all orders where Sales are greater than 1000.

SELECT  * FROM Sample_Superstore
WHERE SALES > 1000;

--Task 2
--Finance says:
--Show all orders where Profit is negative.

SELECT * FROM Sample_Superstore
WHERE PROFIT < 0;

--Task 3
--Regional Manager says:
--Show all orders from California.

SELECT * FROM Sample_Superstore
WHERE STATE = 'CALIFORNIA';

--Task 4
--Manager says:
--Show all Furniture orders.

SELECT * FROM Sample_Superstore
WHERE CATEGORY = 'FURNITURE';

--Task 5
--Show all orders placed after 1-Jan-2017.

SELECT * FROM Sample_Superstore
WHERE Order_Date > '01-JAN-2017';

--Task 6
--Show all orders between:
--01-Jan-2016
--and 31-Dec-2016

SELECT * FROM Sample_Superstore
WHERE Order_Date BETWEEN '01 JAN 2016'  AND '31 DEC 2016';

--Task 7
--Find all customers whose name starts with
--A
--1ST APPROACH
SELECT * FROM Sample_Superstore
WHERE CUSTOMER_NAME LIKE 'A%';
--2ND APPROACH
SELECT * FROM Sample_Superstore
WHERE LEFT(CUSTOMER_NAME,1) = 'A';



--Task 8
--Find all products whose name contains
--Chair

SELECT * FROM Sample_Superstore
WHERE Product_Name LIKE '%CHAIR%';

--Task 9
--Find all orders where
--Discount = 0 AND
--Profit < 0
--This is a real business question.

SELECT * FROM Sample_Superstore
WHERE DISCOUNT = 0 AND PROFIT < 0 ;

--Task 10 ⭐
--This is interview level.
--Find all customers who belong to
--Consumer
--OR
--Corporate
--Do not use two OR conditions.

SELECT * FROM Sample_Superstore
WHERE SEGMENT IN ('CONSUMER', 'CORPORATE');


-- Section B: Aggregation - GROUP BY / HAVING
-- --------------------------------------------------------
USE E_COMMERCE_PROJECT;
--------------------------
--Business Requirement 1
--Manager asks:
--Show total sales for each category.

SELECT CATEGORY, SUM(SALES) AS 'TOTAL SALES' FROM Sample_Superstore
GROUP BY CATEGORY;
---------------------------

--Business Requirement 2
--Show total profit for each region.

SELECT REGION, ROUND(SUM(PROFIT),2) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY REGION;
----------------------------

--Business Requirement 3
--Show average discount for each segment.
--1 APPROACH
SELECT SEGMENT, AVG(DISCOUNT) AS 'AVERAGE DISCOUNT' FROM Sample_Superstore
GROUP BY SEGMENT;
--2 APPROACH
SELECT SEGMENT, ROUND(AVG(DISCOUNT)*100,2) AS 'AVERAGE DISCOUNT' FROM Sample_Superstore
GROUP BY SEGMENT;

-----------------------------

--Business Requirement 4
--Which state generated the highest sales?

SELECT TOP 1 STATE, SUM(SALES) AS 'TOTAL SALES' FROM Sample_Superstore
GROUP BY STATE
ORDER BY SUM(SALES) DESC;

------------------------------

--Business Requirement 5
--Top 5 customers by sales.

SELECT TOP 5 CUSTOMER_ID, SUM(SALES) AS TOTAL_SALES FROM Sample_Superstore
GROUP BY Customer_ID
ORDER BY TOTAL_SALES DESC;

--------------------------------

--Business Requirement 6 ⭐
--Find
--Category
--Total Sales
--Total Profit
--Total Quantity
--in one query.

SELECT CATEGORY, SUM(SALES) AS 'TOTAL SALES', SUM(PROFIT) AS 'TOTAL PROFIT', 
SUM(QUANTITY) AS 'TOTAL QUANTITY' FROM Sample_Superstore
GROUP BY CATEGORY;

--------------------------------------

--Business Requirement 7 ⭐⭐
--Management wants to know
--Which Category is making losses?
--Not individual products.
--Entire category.

SELECT CATEGORY, SUM(PROFIT) AS 'MAKING LOSS' FROM Sample_Superstore
GROUP BY CATEGORY
HAVING SUM(PROFIT) < 0;

SELECT CATEGORY, SUM(PROFIT) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY CATEGORY
ORDER BY SUM(PROFIT) ASC;
-------------------------------------

--Business Requirement 1
--Sales Director wants
--Show Categories in descending order of Total Sales.

SELECT CATEGORY, SUM(SALES) AS 'TOTAL SALES' FROM Sample_Superstore
GROUP BY CATEGORY
ORDER BY SUM(SALES) DESC;

---------------------------------------

--Business Requirement 2
--Show Top 3 States by Profit.

SELECT TOP 3 STATE, SUM(PROFIT) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY STATE
ORDER BY SUM(PROFIT) DESC;

----------------------------------------

--Business Requirement 3
--Show Bottom 5 Products by Profit.

SELECT TOP 5 PRODUCT_ID, PRODUCT_NAME, SUM(PROFIT) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY PRODUCT_ID, PRODUCT_NAME
ORDER BY SUM(PROFIT) ASC;

----------------------------------------

--Business Requirement 4
--Show Categories whose Total Sales are greater than ₹500,000

SELECT CATEGORY, SUM(SALES) AS 'TOTAL SALES' FROM Sample_Superstore
GROUP BY CATEGORY
HAVING SUM(SALES) > 500000;

---------------------------------------

--Business Requirement 5
--Show Regions where Total Profit is positive.
--Again...
--Business is asking about
--groups
--not rows.

SELECT REGION, SUM(PROFIT) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY REGION
HAVING SUM(PROFIT) > 0;

--------------------------------------------

--Business Requirement 6 ⭐
--Show Customers who have placed more than 10 orders.

SELECT CUSTOMER_ID, CUSTOMER_NAME, COUNT(DISTINCT ORDER_ID) AS 'TOTAL ORDERS' FROM Sample_Superstore
GROUP BY Customer_ID, Customer_Name
HAVING COUNT(DISTINCT ORDER_ID) > 10;

-------------------------------------------------

--Business Requirement 7 ⭐⭐
--Find
--Category
--Total Sales
--Average Sales
--Highest Sale
--Lowest Sale
--in one query.

SELECT CATEGORY, SUM(SALES) AS 'TOTAL SALE', AVG(SALES) AS 'AVERAGE SALE', MAX(SALES) AS 'HIGHEST SALE',
MIN(SALES) AS 'LOWEST SALE' FROM Sample_Superstore
GROUP BY CATEGORY;

--------------------------------------------------

--Business Requirement 8 ⭐⭐⭐
--This is almost an interview question.
--Management wants
--Category
--Total Profit
--ordered from
--Highest Profit
--Lowest Profit
--and show only those categories whose profit is greater than 100000.

SELECT CATEGORY, SUM(PROFIT) AS 'TOTAL PROFIT' FROM Sample_Superstore
GROUP BY CATEGORY
HAVING SUM(PROFIT) > 100000
ORDER BY SUM(PROFIT) DESC;


-- Section C: String Functions & CASE WHEN
-- --------------------------------------------------------
--Business Requirement 1
--Management wants the customer's first name only.
--Example
--Claire Gute
--Claire

select SUBSTRING(customer_name,1,charindex(' ',customer_name)) as 'FIRST NAME', customer_name
from Sample_Superstore;
-- FOR THE VERIFICATION I HAVE ADDED CUSTOMER_NAME COLUMN ALSO WHETHER IT IS GIVING CORRECT OR NOT
----------------------------------------

--Business Requirement 2
--Show customer names in UPPERCASE.
--Example
--Claire Gute
--CLAIRE GUTE

SELECT UPPER(CUSTOMER_NAME) AS 'CUSTOMER NAME IN UPPER CASE' FROM Sample_Superstore;

---------------------------------------------

--Business Requirement 3
--Show customer names in lowercase.

SELECT LOWER(CUSTOMER_NAME) AS 'CUSTOMER NAME IN LOWER CASE' FROM Sample_Superstore;

-------------------------------------------

--Business Requirement 4
--Find the length of every Product Name.
--Show
--Product_Name
--Length

SELECT PRODUCT_NAME, LEN(PRODUCT_NAME) AS 'LENGHTH OF PRODUCT NAME' FROM Sample_Superstore;

-----------------------------------------------------
--Business Requirement 5
--Show
--Customer Name
--City
--State
--as
--Claire Gute - Henderson - Kentucky
--in one column.

SELECT CONCAT(CUSTOMER_NAME, ' - ', CITY,' - ', STATE) AS 'CUSTOMER_DETAILS' FROM Sample_Superstore; 

-----------------------------------------------------------

--Business Requirement 6 ⭐
--Management wants
--Sales
--Category
--displayed as
--Furniture - 261.96
--in one column.

SELECT CONCAT(CATEGORY, ' - ', ROUND(SALES, 2)) AS 'SALES & CATEGORY' FROM Sample_Superstore;

----------------------------------------------------

--Business Requirement 7 ⭐⭐ (CASE WHEN)
--Create a new column called
--Profit_Status
--Rules
--Profit > 0
--Profit
--Profit = 0
--Break Even
--Profit < 0
--Loss

SELECT ROUND(PROFIT,2) AS 'PROFIT', CASE WHEN PROFIT > 0 THEN 'PROFIT'
					WHEN PROFIT = 0 THEN 'BREAK EVEN'
					WHEN PROFIT < 0 THEN 'LOSS'
					END AS 'PROFIT_STATUS'
FROM Sample_Superstore;
-- ADDED PROFIT COLUMN WITH ROUND FOR CROSS CHECK AND MORE VISIBILITY SAME I AM GOING TO DO WITH 8 AND 9 REQUIREMENT
-------------------------------------------

--Business Requirement 8 ⭐⭐⭐
--Create another column
--Discount_Status
--Rules
--Discount = 0
--No Discount
--Discount > 0
--Discount Given

SELECT ROUND(DISCOUNT,2) AS 'DISCOUNT', CASE WHEN DISCOUNT = 0 THEN 'NO DISCOUNT'
											 WHEN DISCOUNT > 0 THEN 'DISCOUNT GIVEN' END AS 'DISCOOUNT STATUS'
											 FROM Sample_Superstore;
											
------------------------------------------------

--Business Requirement 9 ⭐⭐⭐⭐
--Management wants
--Sales Category
--Rules
--Sales >=1000
--High Sales
--Sales between 500 and 999
--Medium Sales
--Sales <500
--Low Sales
--Use one SQL query.

SELECT ROUND(SALES,2) AS 'SALES', CASE WHEN SALES >= 1000 THEN 'HIGH SALES'
			   WHEN SALES BETWEEN 500 AND 999 THEN 'MEDIUM SALES'
			   WHEN SALES < 500 THEN ' LOW SALES' END AS 'CATEGORY SALES' FROM Sample_Superstore;


-- Section D: Multi-table JOINS (on the normalized schema)
-- --------------------------------------------------------
-- NOW WE ARE GOING TO USE JOINS

--Business Requirement 1 ⭐ (Easy)
--Management wants:
--Customer Name
--Order Date
--Ship Mode
--Question: Which tables are required?

SELECT CUSTOMER_NAME, ORDER_DATE, SHIP_MODE FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON C.CUSTOMER_ID = O.CUSTOMER_ID;

--------------------------------------------------------------

--Business Requirement 2 ⭐
--Finance wants:
--Customer Name
--Product Name
--Sales
--Profit
--Show every sale.

SELECT CUSTOMER_NAME, PRODUCT_NAME, SALES, PROFIT FROM SALE S INNER JOIN PROD P ON S.PRODUCT_ID = P.PRODUCT_ID
INNER JOIN ORDER_DATA O ON S.ORDER_ID = O.ORDER_ID INNER JOIN CUSTOMER C ON C.CUSTOMER_ID = O.CUSTOMER_ID;

--------------------------------------------------------------

--Business Requirement 3 ⭐⭐
--Sales Manager wants:
--Show:
--Order ID
--Customer Name
--Number of Products in that Order

SELECT O.ORDER_ID, C.CUSTOMER_NAME, COUNT(P.PRODUCT_ID) 'NO. OF PRODUCTS' FROM ORDER_DATA O
INNER JOIN CUSTOMER C ON O.CUSTOMER_ID = C.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
INNER JOIN PROD P ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY O.ORDER_ID, C.CUSTOMER_NAME;

--------------------------------------------------------------

--Business Requirement 4 ⭐⭐
--Management wants:
--Find the Top 10 Customers by Total Sales.
--Show:
--Customer Name
--Total Sales

SELECT TOP 10 CUSTOMER_NAME, SUM(SALES) AS 'TOTAL SALES' FROM CUSTOMER C INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID
INNER JOIN SALE S ON O.ORDER_ID = S.ORDER_ID
GROUP BY CUSTOMER_NAME
ORDER BY SUM(SALES) DESC;

-----------------------------------------------------------

--Business Requirement 5 ⭐⭐⭐
--Find the Top 5 Products by Profit.
--Show:
--Product Name
--Total Profit

SELECT TOP 5 PRODUCT_NAME, SUM(PROFIT) AS 'TOTAL PROFIT' FROM PROD P INNER JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY PRODUCT_NAME
ORDER BY SUM(PROFIT) DESC;

-----------------------------------------------------------

--Business Requirement 6 ⭐⭐⭐
--Management asks:
--Which Customer purchased the maximum number of products?
--Not orders.
--Products.

SELECT C.CUSTOMER_ID, CUSTOMER_NAME, COUNT(P.PRODUCT_ID) AS 'TOTAL PRODUCT PURCHASED'
FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
INNER JOIN PROD P ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY C.CUSTOMER_ID, CUSTOMER_NAME
ORDER BY COUNT(P.PRODUCT_ID) DESC;

-----------------------------------------------------------

--Business Requirement 7 ⭐⭐⭐
--Find the Top 3 Cities by Total Sales.
--Remember...
--The City is not in the Customer table anymore.
--Think carefully.

SELECT TOP 3 O.CITY, SUM(SALES) AS 'TOTAL SALES' FROM ORDER_DATA O INNER JOIN SALE S ON O.ORDER_ID = S.ORDER_ID
GROUP BY O.CITY
ORDER BY SUM(SALES) DESC;

-----------------------------------------------------------

--Business Requirement 8 ⭐⭐⭐⭐ (Interview)
--Show
--Customer Name
--Product Name
--Quantity
--Sales
--Order Date
--Sort by Sales descending.
--This will require joining multiple tables.

SELECT C.CUSTOMER_NAME, P.PRODUCT_NAME, S.QUANTITY, S.SALES, O.ORDER_DATE FROM CUSTOMER C INNER JOIN
ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID INNER JOIN PROD P
ON P.PRODUCT_ID = S.PRODUCT_ID
ORDER BY S.SALES DESC;

-----------------------------------------------------------

--Business Requirement 9 ⭐⭐⭐⭐ (Interview)
--Find customers who purchased Furniture.
--Show only unique customer names.

SELECT DISTINCT C.CUSTOMER_NAME FROM CUSTOMER C INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID
INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID INNER JOIN PROD P ON P.PRODUCT_ID = S.PRODUCT_ID
WHERE CATEGORY = 'FURNITURE';


-----------------------------------------------------------

--Business Requirement 10 ⭐⭐⭐⭐⭐ (Real Company)
--CEO asks:
--For each Category show:
--Total Sales
--Total Profit
--Number of Orders
--Number of Customers
--One query.

SELECT P.CATEGORY, SUM(S.SALES) AS 'TOTAL SALES', SUM(S.PROFIT) AS 'TOTAL PROFIT',
COUNT(DISTINCT O.ORDER_ID) AS 'NO OF ORDERS',
COUNT(DISTINCT C.CUSTOMER_ID) AS 'NO OF CUSTOMER' FROM 
PROD P INNER JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID INNER JOIN ORDER_DATA O
ON O.ORDER_ID = S.ORDER_ID INNER JOIN CUSTOMER C ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY P.CATEGORY;

-- USING DISTINCT IN ORDER_ID AND CUSTOMER_ID BECAUSE THOSE CAN BE FOUND DUPLICATE......
-----------------------------------------------------------

--Bonus Question (No SQL)
--Suppose I ask:
--"Show all customers, even those who have never placed an order."
--Would you use:
--INNER JOIN
--LEFT JOIN
--RIGHT JOIN
--FULL JOIN
--Don't write SQL.
--Just tell me which JOIN and why.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SALES FROM CUSTOMER C LEFT JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID
LEFT JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
WHERE SALES <=0;

-----------------------------------------------------------

--Business Requirement 11 ⭐⭐
--Find customers whose total sales are greater than the average total sales of all customers.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS 'TOTAL_SALES' FROM CUSTOMER C INNER JOIN ORDER_DATA O 
ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME
HAVING SUM(S.SALES) > (SELECT AVG(TOTAL_SALES) FROM (SELECT SUM(S.SALES) AS TOTAL_SALES FROM SALE S 
INNER JOIN ORDER_DATA O ON O.ORDER_ID = S.ORDER_ID INNER JOIN CUSTOMER C ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY C.CUSTOMER_ID) AS 
TEMP_SALE_TABLE);

-----------------------------------------------------------

--Business Requirement 12 ⭐⭐⭐
--Find products that have never been sold.
--Think before writing.

SELECT P.PRODUCT_ID, P.PRODUCT_NAME, S.SALES FROM PROD P LEFT JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID
WHERE QUANTITY <=0 OR S.SALES IS NULL;
--2ND APPROACH
SELECT P.PRODUCT_ID, P.PRODUCT_NAME FROM PROD P LEFT JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID
WHERE P.PRODUCT_ID NOT IN (SELECT PRODUCT_ID FROM SALE);

-----------------------------------------------------------

--Business Requirement 13 ⭐⭐⭐
--Find customers who have placed more orders than the average customer.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, COUNT(O.ORDER_ID) AS 'TOTAL ORDERS' FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME
HAVING COUNT(O.ORDER_ID) > (SELECT AVG(ORDER_COUNT) FROM (SELECT COUNT(ORDER_ID) AS ORDER_COUNT FROM ORDER_DATA GROUP BY
CUSTOMER_ID) AS TEMP_ORDER_COUNT);

-----------------------------------------------------------

--Business Requirement 14 ⭐⭐⭐⭐
--Find the second highest selling customer.
--Do not use TOP 2.


SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS '2ND HIGHEST SALE' FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME
ORDER BY SUM(S.SALES) DESC;
-- ABOVE QUERY IS FOR VERIFICATION

--1ST APPROACH
WITH SECONDRANK AS (SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS TOTAL_SALES,
DENSE_RANK() OVER (ORDER BY SUM(S.SALES) DESC) AS SALARY_RANK
FROM CUSTOMER C INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S
ON S.ORDER_ID = O.ORDER_ID GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME) 
SELECT CUSTOMER_ID, CUSTOMER_NAME,TOTAL_SALES FROM SECONDRANK WHERE SALARY_RANK = 2;

--2ND APPROACH
WITH RANK_CUSTOMER AS (SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS TOTAL_SALES FROM CUSTOMER C INNER JOIN
ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID GROUP BY C.CUSTOMER_ID, 
C.CUSTOMER_NAME)
SELECT C1.CUSTOMER_ID, C1.CUSTOMER_NAME, C1.TOTAL_SALES FROM RANK_CUSTOMER C1 LEFT JOIN RANK_CUSTOMER C2
ON C2.TOTAL_SALES > C1.TOTAL_SALES
GROUP BY C1.CUSTOMER_ID, C1.CUSTOMER_NAME, C1.TOTAL_SALES
HAVING COUNT(DISTINCT C2.TOTAL_SALES) = 1;
--ABOVE QUERY IS ALSO CALLED FROM SECOND PART SELF JOIN
----------------------------------------------------------------

--Business Requirement 15 ⭐⭐⭐⭐⭐ (Interview)
--Management asks:
--For every customer show:
--Customer Name
--Total Sales
--Customer Rank based on Total Sales
--If two customers have the same sales:
--1000
--1000
--900
--Should the ranking be
--1
--1
--3
--or
--1
--1
--2

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS 'TOTAL SALES', 
DENSE_RANK() OVER(ORDER BY SUM(S.SALES) DESC) AS 'TOP CUSTOMER'
FROM CUSTOMER C LEFT JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID
LEFT JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME;

--------------------------------------------------------------

--Business Requirement 16 ⭐⭐
--Management wants to know:
--Show customers who have purchased Technology products.
--Condition:
--Do not use IN.
--Do not use JOIN in the main query.
--Use EXISTS.

SELECT DISTINCT CUSTOMER_ID1, CUSTOMER_NAME1, CATEGORY_1 FROM (SELECT C.CUSTOMER_ID AS CUSTOMER_ID1,
C.CUSTOMER_NAME AS CUSTOMER_NAME1, P.CATEGORY AS CATEGORY_1 FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID INNER JOIN PROD P 
ON P.PRODUCT_ID = S.PRODUCT_ID WHERE CATEGORY = 'TECHNOLOGY') AS NEW_TEMP_TABLE

SELECT CUSTOMER_ID, CUSTOMER_NAME FROM CUSTOMER C
WHERE EXISTS (SELECT 1 FROM ORDER_DATA O INNER JOIN SALE S ON O.ORDER_ID= S.ORDER_ID INNER JOIN PROD P
ON P.PRODUCT_ID = S.PRODUCT_ID WHERE O.CUSTOMER_ID = C.CUSTOMER_ID AND P.CATEGORY = 'TECHNOLOGY');

--------------------------------------------------------------

--Business Requirement 17 ⭐⭐⭐
--Management wants:
--Show customers who have never purchased Furniture products.
--Condition:
--Use NOT EXISTS.

SELECT CUSTOMER_ID, CUSTOMER_NAME FROM CUSTOMER C WHERE NOT EXISTS (SELECT 1 FROM ORDER_DATA O INNER JOIN 
SALE S ON S.ORDER_ID = O.ORDER_ID INNER JOIN PROD P ON P.PRODUCT_ID = S.PRODUCT_ID WHERE O.CUSTOMER_ID = C.CUSTOMER_ID
AND P.CATEGORY = 'FURNITURE');

--------------------------------------------------------------

--Business Requirement 18 ⭐⭐⭐
--Management asks:
--Show all products that have been sold at least once.
--Use EXISTS.

SELECT PRODUCT_ID, PRODUCT_NAME FROM PROD P WHERE EXISTS (SELECT 1 FROM SALE S WHERE S.PRODUCT_ID = P.PRODUCT_ID);

SELECT DISTINCT P.PRODUCT_ID FROM PROD P LEFT JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID
WHERE P.PRODUCT_ID IN (SELECT PRODUCT_ID FROM SALE);
-- FOR VERIFICATION I HAVE USED ABOVE QUERY 

--------------------------------------------------------------

--Business Requirement 19 ⭐⭐⭐⭐
--Management asks:
--Show products that have never been sold.
--Use NOT EXISTS.

SELECT P.PRODUCT_ID, P.PRODUCT_NAME FROM PROD P WHERE NOT EXISTS (SELECT 1 FROM SALE S WHERE S.PRODUCT_ID = P.PRODUCT_ID);

SELECT DISTINCT P.PRODUCT_ID FROM PROD P LEFT JOIN SALE S ON P.PRODUCT_ID = S.PRODUCT_ID
WHERE P.PRODUCT_ID NOT IN (SELECT PRODUCT_ID FROM SALE);
-- FOR VERIFICATION I HAVE USED ABOVE QUERY 

--------------------------------------------------------------

--Business Requirement 20 ⭐⭐⭐⭐⭐
--Sales Manager wants:
--Find customers who purchased both:
--Furniture
--Technology
--Use EXISTS.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME FROM CUSTOMER C WHERE EXISTS (SELECT 1 FROM SALE S INNER JOIN PROD P 
ON P.PRODUCT_ID = S.PRODUCT_ID INNER JOIN ORDER_DATA O ON O.CUSTOMER_ID = C.CUSTOMER_ID
WHERE O.CUSTOMER_ID = C.CUSTOMER_ID AND P.CATEGORY = 'TECHNOLOGY' ) AND EXISTS (SELECT 1 FROM SALE S1 INNER JOIN 
PROD P2 ON S1.PRODUCT_ID = P2.PRODUCT_ID INNER JOIN ORDER_DATA O2 ON O2.CUSTOMER_ID = C.CUSTOMER_ID
WHERE O2.CUSTOMER_ID = C.CUSTOMER_ID AND P2.CATEGORY = 'FURNITURE');

-- ABOVE QUERY I HAVE WRITTEN FOR VERIFICATION BECAUSE FIRST QUERY GIVEN 0 ROWS

--------------------------------------------------------------
