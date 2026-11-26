
-- ==========================================================
-- 07. ADVANCED SQL
-- ==========================================================

-- Section A: Subqueries (simple, correlated) & Window Functions
-- (ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, PARTITION BY)
-- --------------------------------------------------------
--Module 2 - Correlated Subqueries
--Business Requirement 21 ⭐⭐⭐
--Find customers whose total sales are higher than their region's average sales.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS 'TOTAL_SALES', O.REGION FROM CUSTOMER C INNER JOIN ORDER_DATA O
ON O.CUSTOMER_ID = C.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION
HAVING SUM(S.SALES) > (SELECT AVG(AVG_SALES) FROM (SELECT SUM(S2.SALES) AS AVG_SALES FROM SALE S2
INNER JOIN ORDER_DATA O2 ON O2.ORDER_ID= S2.ORDER_ID
WHERE O2.REGION = O.REGION
GROUP BY O2.CUSTOMER_ID
) AS NEW_TABLE_REGION)

--------------------------------------------------------------

--Business Requirement 22 ⭐⭐⭐⭐
--Find each customer's latest order.
--Do not use TOP.
--Do not use MAX() directly in the SELECT list.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.ORDER_DATE FROM CUSTOMER C INNER JOIN ORDER_DATA O 
ON O.CUSTOMER_ID = C.CUSTOMER_ID
WHERE C.CUSTOMER_ID IN (SELECT CUSTOMER_ID1 FROM (SELECT C2.CUSTOMER_ID AS CUSTOMER_ID1, MAX(O2.ORDER_DATE) AS 'LATEST ORDER'
FROM 
ORDER_DATA O2 INNER JOIN CUSTOMER C2 ON C2.CUSTOMER_ID = O2.CUSTOMER_ID GROUP BY C2.CUSTOMER_ID
) AS NEW_MAX_ORDER1);

--------------------------------------------------------------

--Business Requirement 23 ⭐⭐⭐⭐
--Find products whose profit is greater than the average profit of their category.
--Example:
--Furniture Average Profit = 80
--Show only Furniture products whose profit > 80.

SELECT P1.PRODUCT_ID, P1.PRODUCT_NAME FROM PROD P1 INNER JOIN SALE S1 ON S1.PRODUCT_ID = P1.PRODUCT_ID
GROUP BY P1.PRODUCT_ID, P1.PRODUCT_NAME, P1.CATEGORY
HAVING SUM(S1.PROFIT) > (SELECT AVG(PROFIT_REGION) FROM (SELECT SUM(S2.PROFIT) AS PROFIT_REGION FROM PROD P2
INNER JOIN SALE S2 ON S2.PRODUCT_ID = P2.PRODUCT_ID WHERE P2.CATEGORY = P1.CATEGORY
GROUP BY P2.CATEGORY, P2.PRODUCT_ID, P2.PRODUCT_NAME) AS NEW_PROFIT_CATEGORY);

--------------------------------------------------------------

--Module 3 - Interview Questions
--Business Requirement 24 ⭐⭐⭐⭐
--Show
--Customer Name
--Number of Orders
--Number of Products Purchased
--Total Sales
--Average Order Value
--One query.

SELECT C.CUSTOMER_NAME, C.CUSTOMER_ID, COUNT(DISTINCT O.ORDER_ID) AS 'TOTAL_ORDERS', 
COUNT(DISTINCT P.PRODUCT_ID) AS 'TOTAL PRODUCT PURCHASED', SUM(S.SALES) AS 'TOTAL SALES', 
SUM(S.SALES) / COUNT(DISTINCT O.ORDER_ID) AS 'AVG SALES'
FROM CUSTOMER C INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID
INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID INNER JOIN PROD P
ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY CUSTOMER_NAME, C.CUSTOMER_ID
--HAVING COUNT(DISTINCT O.ORDER_ID) > COUNT(DISTINCT P.PRODUCT_ID); -- JUST CHECKED TILL ABOVE QUERY IS WRITE OR NOT

--------------------------------------------------------------

--Business Requirement 25 ⭐⭐⭐⭐⭐
--CEO asks:
--For every Region show:
--Best Customer
--Total Sales
--Rank within Region
--You may use DENSE_RANK() if required.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION, SUM(S.SALES) AS 'TOTAL SALES', 
DENSE_RANK() OVER (PARTITION BY O.REGION ORDER BY SUM(S.SALES) DESC) AS 'RANK WITH REGION' FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON O.CUSTOMER_ID = C.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION;
-- WRITTEN THIS QUERY WHERE ALL CUSTOMER SHOWN AS PER THE RANK

WITH NEW_RANK_REGION_WISE AS (SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION, SUM(S.SALES) AS TOTAL_SALES, 
DENSE_RANK() OVER (PARTITION BY O.REGION ORDER BY SUM(S.SALES) DESC) AS RANK_WITH_REGION FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON O.CUSTOMER_ID = C.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION)
SELECT CUSTOMER_ID, CUSTOMER_NAME, REGION, TOTAL_SALES, RANK_WITH_REGION FROM NEW_RANK_REGION_WISE
WHERE RANK_WITH_REGION BETWEEN 1 AND 10;
-- TOP 10 CUSTOMER FROM EVERY REGION 

-----------------------------------------------------------------------

--Business Requirement 26 ⭐⭐
--Show every customer with:
--Customer Name
--Total Sales
--ROW_NUMBER()
--RANK()
--DENSE_RANK()
--Display all three rankings side by side.
--Then explain why they differ.

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, SUM(S.SALES) AS 'TOTAL SALES',
ROW_NUMBER() OVER (ORDER BY SUM(S.SALES) DESC) AS 'ROW NO',
RANK() OVER(ORDER BY SUM(S.SALES) DESC) AS 'RANK NO', 
DENSE_RANK() OVER(ORDER BY SUM(S.SALES) DESC) AS 'DENSE NO' FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON O.CUSTOMER_ID = C.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME;

-----------------------------------------------------------------

--Business Requirement 27 ⭐⭐⭐
--Find the Top 3 customers using:
--ROW_NUMBER()
--RANK()
--DENSE_RANK()
--Compare the outputs.

SELECT TOP 3 C.CUSTOMER_ID, C.CUSTOMER_NAME, RANK() OVER (ORDER BY SUM(S.SALES) DESC) AS 'ROW RANK',
DENSE_RANK() OVER(ORDER BY SUM(S.SALES) DESC) AS 'DENSE_RANK' FROM CUSTOMER C INNER JOIN ORDER_DATA O ON
C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME;

-----------------------------------------------------------------

--Business Requirement 28 ⭐⭐⭐
--Management wants:
--For every region,
--show the Top 2 customers.
--Use PARTITION BY.

WITH REGION_RANK AS (SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION, 
DENSE_RANK() OVER (PARTITION BY O.REGION ORDER BY SUM(S.SALES) DESC) AS CUSTOMER_RANK FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION)
SELECT R.CUSTOMER_ID, R.CUSTOMER_NAME, R.REGION, R.CUSTOMER_RANK  FROM REGION_RANK R
WHERE R.REGION IN ('CENTRAL', 'SOUTH', 'WEST', 'EAST') AND (R.CUSTOMER_RANK BETWEEN 1 AND 2);
-- ABOVE QUERY IS CORRECT 


SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION, 
DENSE_RANK() OVER (PARTITION BY O.REGION ORDER BY SUM(S.SALES) DESC) AS CUSTOMER_RANK FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
WHERE C.CUSTOMER_ID IN (SELECT CUSTOMER_ID1 FROM (SELECT C2.CUSTOMER_ID AS CUSTOMER_ID1,
DENSE_RANK() OVER (PARTITION BY O2.REGION ORDER BY SUM(S2.SALES) DESC) AS RANK1  FROM CUSTOMER C2 INNER JOIN
ORDER_DATA O2 ON C2.CUSTOMER_ID = O2.CUSTOMER_ID INNER JOIN SALE S2 ON S2.ORDER_ID = O2.ORDER_ID
GROUP BY C2.CUSTOMER_ID, O2.REGION) AS NEW_TABLE 
WHERE RANK1 BETWEEN 1 AND 2) 
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION;

------------------------------------------------------------

--Business Requirement 29 ⭐⭐⭐⭐
--For every customer,
--show:
--Current Order Date
--Previous Order Date
--Use LAG().

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.ORDER_DATE AS 'CURRENT ORDER DATE', 
LAG(O.ORDER_DATE,1, O.ORDER_DATE) OVER (PARTITION BY C.CUSTOMER_ID ORDER BY O.ORDER_DATE) AS 'PREVIOUS ORDER DATE' FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON O.CUSTOMER_ID = C.CUSTOMER_ID;

------------------------------------------------------------

--Business Requirement 30 ⭐⭐⭐⭐
--For every customer,
--show:
--Current Order Date
--Next Order Date
--Use LEAD().

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.ORDER_DATE AS 'CURRENT ORDER DATE', 
LEAD(O.ORDER_DATE,1,O.ORDER_DATE) OVER (PARTITION BY C.CUSTOMER_ID ORDER BY O.ORDER_DATE)AS 'NEXT ORDER DATE' 
FROM CUSTOMER C INNER JOIN ORDER_DATA O 
ON O.CUSTOMER_ID = C.CUSTOMER_ID

------------------------------------------------------------

--Business Requirement 31 ⭐⭐⭐⭐⭐
--Show the time gap (in days) between two consecutive orders for each customer.
--Hint:
--LAG()
--DATEDIFF()

SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, 
DATEDIFF(DD, LAG(O.ORDER_DATE) OVER (PARTITION BY C.CUSTOMER_ID ORDER BY O.ORDER_DATE),O.ORDER_DATE)
AS 'GAPS BETWEEN 2 ORDERS'
FROM CUSTOMER C INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID;

------------------------------------------------------------

--Business Requirement 32 ⭐⭐⭐⭐⭐ (Interview)
--For every region,
--find:
--Top Customer
--Second Customer
--Third Customer
--Return them in one result.

WITH REGION_RANK AS (SELECT C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION, 
DENSE_RANK() OVER (PARTITION BY O.REGION ORDER BY SUM(S.SALES) DESC) AS CUSTOMER_RANK FROM CUSTOMER C
INNER JOIN ORDER_DATA O ON C.CUSTOMER_ID = O.CUSTOMER_ID INNER JOIN SALE S ON S.ORDER_ID = O.ORDER_ID
GROUP BY C.CUSTOMER_ID, C.CUSTOMER_NAME, O.REGION)
SELECT R.CUSTOMER_ID, R.CUSTOMER_NAME, R.REGION, R.CUSTOMER_RANK  FROM REGION_RANK R
WHERE R.REGION IN ('CENTRAL', 'SOUTH', 'WEST', 'EAST') AND (R.CUSTOMER_RANK BETWEEN 1 AND 3);

--------------------------------------------------------------------

-- Section B: CTEs, Recursive CTE, Running Totals
-- --------------------------------------------------------
--Business Requirement 63 ⭐⭐
--CTE (Common Table Expression)
--Management wants:
--Find the Top 5 Customers based on Total Sales.
--Conditions
--Use a CTE.
--Do not use a subquery.
--Show:
--Customer_ID
--Customer_Name
--Total_Sales

with ct_table_customer_sales as
(
	select c.customer_id, c.customer_name, sum(s.sales) as total_sales from customer c
	inner join order_data o on o.customer_id = c.customer_id inner join sale s on s.ORDER_ID = o.order_id
	group by c.CUSTOMER_ID, c.CUSTOMER_NAME
)

select top 5 customer_id, customer_name, total_sales from ct_table_customer_sales
order by total_sales desc;

----------------------------------------------------------

-- creating one table for learning purpose

CREATE TABLE EMPLOYEE
(
    EMPLOYEE_ID INT PRIMARY KEY,
    EMPLOYEE_NAME VARCHAR(50),
    MANAGER_ID INT NULL
);

INSERT INTO EMPLOYEE
VALUES
(1,'CEO',NULL),
(2,'Manager A',1),
(3,'Manager B',1),
(4,'Team Lead',2),
(5,'Developer',4);

SELECT *
FROM EMPLOYEE;

-----------------------------------------------------------------

--Business Requirement 64 ⭐⭐⭐
--Recursive CTE
--Before writing SQL, I want you to understand why Recursive CTE exists.
--Imagine this employee table:
--Employee_ID	Employee_Name	Manager_ID
--1	CEO	NULL
--2	Manager A	1
--3	Manager B	1
--4	Team Lead	2
--5	Developer	4
--Question:
--If I ask:
--"Show the complete reporting hierarchy under the CEO."
--Can a normal JOIN solve it?

with cte_employee as 
(
	select employee_id, employee_name, manager_id, 1 as management_level from EMPLOYEE where manager_id is null

	union all

	select e.employee_id, e.employee_name, e.manager_id, c.management_level + 1 as management_level
	from employee e inner join 
	cte_employee c on e.MANAGER_ID = c.EMPLOYEE_ID 
)
select employee_id, employee_name, manager_id, management_level from cte_employee;

---------------------------------------------------

-- creating sales table for practice - 

CREATE TABLE MONTHLY_SALES
(
    CATEGORY VARCHAR(30),
    SALES INT
);

INSERT INTO MONTHLY_SALES
VALUES
('Furniture',100),
('Technology',200),
('Office Supplies',150);

SELECT *
FROM MONTHLY_SALES;

----------------------------------------------------------

--Business Requirement 65 ⭐⭐⭐⭐
--pivot
--management want monthly_sales table like this - 
--| Furniture | Technology | Office Supplies |
--| --------: | ---------: | --------------: |
--|       100 |        200 |             150 |

select * from MONTHLY_SALES;

select * from 
(
	select category, sales from MONTHLY_SALES
) as new_pivot_table
pivot
(
	sum(sales) for category in ([Furniture],  [Technology],[Office Supplies])
) as pivot_table;

--select category, sales from MONTHLY_SALES
--pivot
--(
--	sum(sales) for category in ([Furniture],  [Technology],[Office Supplies])
--) as pivot_table; -- just for my thinking and checking in internet why does this can't be accepted instead of first query....

----------------------------------------------------------------

--Your Challenge 1 ⭐
--Without using PIVOT yet:
--Write a query that gives you this output using only CASE WHEN.
--Expected output
--Furniture	Technology	Office Supplies
--100	200	150
--Hint:
--Think about:
--SUM()
--CASE WHEN
--This exercise will help you understand what PIVOT is doing internally.

select sum(case when category = 'furniture' then (sales) else 0 end ) as 'furniture',
	   sum(case when category = 'office supplies' then (sales) else 0 end ) as 'office supplies',
	   sum(case when category = 'technology' then (sales) else 0 end) as 'technology'
	   from monthly_sales;
		
-- inserting more data for confirmation 

INSERT INTO MONTHLY_SALES
VALUES
('Furniture',200),
('Technology',200),
('Office Supplies',550);

---------------------------------------------------------------

--Business Requirement 66 ⭐⭐

-- Need to create table and insert some data

CREATE TABLE SALES_BY_MONTH
(
    MONTH_NAME VARCHAR(20),
    CATEGORY VARCHAR(30),
    SALES INT
);

INSERT INTO SALES_BY_MONTH
VALUES
('January','Furniture',120),
('January','Technology',300),
('January','Office Supplies',180),

('February','Furniture',200),
('February','Technology',400),
('February','Office Supplies',250),

('March','Furniture',250),
('March','Technology',450),
('March','Office Supplies',300);

select * from SALES_BY_MONTH;

--| Month    | Furniture | Technology | Office Supplies |
--| -------- | --------: | ---------: | --------------: |
--| January  |       120 |        300 |             180 |
--| February |       200 |        400 |             250 |
--| March    |       250 |        450 |             300 |


select * from
	(select month_name, category, sales from SALES_BY_MONTH ) as new_table
	pivot
	(sum(sales) for category in ([Furniture], [office supplies], [technology]))
	as pivot_table
	order by month_name;

------------------------------------------------------------------------------

--Business Requirement 67 ⭐⭐⭐
--Management wants this report:
--Current data
--Region	Category	Sales
--East	Furniture	100
--East	Technology	200
--West	Furniture	150
--West	Technology	300
--Expected output
--Region	Furniture	Technology
--East	100	200
--West	150	300
--Create the table yourself and solve it using PIVOT.

create table region_wise_sale
(Region varchar(10), category varchar(30), sales int);

select * from region_wise_sale;

INSERT INTO region_wise_sale
VALUES ('EAST', 'FURNITURE', 100), ('EAST', 'TECHNOLOGY', 100), ('WEST', 'FURNITURE', 150),
('WEST', 'TECHNOLOGY', 300);

SELECT * FROM region_wise_sale;

SELECT * FROM 
	(SELECT REGION, CATEGORY, SALES FROM region_wise_sale) AS NEW_TABLE
	PIVOT
	(SUM(SALES) FOR CATEGORY IN ([FURNITURE], [TECHNOLOGY])) AS PIVOT_TABLE;

----------------------------------------------------------------------------

--Business Requirement 68 ⭐⭐⭐⭐
--Now make it slightly harder.
--Data
--Year	Region	Category	Sales
--2024	East	Furniture	100
--2024	East	Technology	200
--2024	West	Furniture	300
--2024	West	Technology	400
--2025	East	Furniture	250
--2025	East	Technology	350
--Expected output
--Year	Region	Furniture	Technology
--2024	East	100			200
--2024	West	300			400
--2025	East	250			350

CREATE TABLE YEAR_AND_REGION_WISE_SALE
(YEAR SMALLINT, REGION VARCHAR(10), CATEGORY VARCHAR(30), SALES INT);

SELECT * FROM YEAR_AND_REGION_WISE_SALE;

INSERT INTO YEAR_AND_REGION_WISE_SALE
VALUES (2024, 'EAST', 'FURNITURE', 100), (2024, 'EAST', 'TECHNOLOGY', 200), (2024, 'WEST', 'FURNITURE', 300),
(2024, 'WEST', 'FURNITURE', 400), (2025, 'EAST', 'FURNITURE', 250), (2025, 'EAST', 'TECHNOLOGY', 350);

SELECT * FROM YEAR_AND_REGION_WISE_SALE;

SELECT * FROM 
(SELECT YEAR, REGION, CATEGORY, SALES FROM YEAR_AND_REGION_WISE_SALE) AS NEW_TABLE 
PIVOT
(SUM(SALES)  FOR CATEGORY IN ([FURNITURE], [TECHNOLOGY]) ) AS PIVOT_TABLE
ORDER BY YEAR ASC;
-- ABOVE QUERY NOT WORKING AS EXPECTED BECAUSE OF DATA INPUT

DELETE FROM YEAR_AND_REGION_WISE_SALE;

INSERT INTO YEAR_AND_REGION_WISE_SALE
VALUES
(2024,'EAST','FURNITURE',100),
(2024,'EAST','TECHNOLOGY',200),
(2024,'WEST','FURNITURE',300),
(2024,'WEST','TECHNOLOGY',400),
(2025,'EAST','FURNITURE',250),
(2025,'EAST','TECHNOLOGY',350);

-----------------------------------------------------------------------------

--Unpivot
--creating one table for learning purpose

CREATE TABLE SALES_PIVOT
(
    Furniture INT,
    Technology INT,
    [Office Supplies] INT
);

INSERT INTO SALES_PIVOT
VALUES
(
300,
400,
200
);

select * from sales_pivot;

--Business Requirement 69 ⭐⭐
--Management says:
--"We received an Excel file."
--Current data:
--Furniture	Technology	Office Supplies
--300	400	200
--But our database requires this format:
--Category	Sales
--Furniture	300
--Technology	400
--Office Supplies	200

SELECT CATEGORY, SALES FROM SALES_PIVOT
UNPIVOT (SALES FOR CATEGORY IN(FURNITURE, TECHNOLOGY,[OFFICE SUPPLIES])) AS NEW_TABLE;

--WITHOUT UNPIVOT
SELECT 'FURNITURE' AS CATEGORY, FURNITURE AS SALES FROM SALES_PIVOT
UNION ALL
SELECT 'TECHNOLOGY' AS CATEGORY, TECHNOLOGY AS SALES FROM SALES_PIVOT
UNION ALL
SELECT 'OFFICE SUPPLIES' AS CATEGORY, [OFFICE SUPPLIES] AS SALES FROM SALES_PIVOT;

------------------------------------------------------------------------

--Business Requirement 70 ⭐⭐⭐

CREATE TABLE YEARLY_SALES_PIVOT
(
    YEAR INT,
    Furniture INT,
    Technology INT,
    [Office Supplies] INT
);

INSERT INTO YEARLY_SALES_PIVOT
VALUES
(2024,100,200,300),
(2025,150,250,350),
(2026,175,275,375);

SELECT * FROM YEARLY_SALES_PIVOT;
-- WE NEED TO UNPIVOT THIS LIKE - YEAR, CATEGORY, SALES

SELECT YEAR, CATEGORY, SALES FROM YEARLY_SALES_PIVOT 
UNPIVOT
(
	SALES FOR CATEGORY IN (FURNITURE, TECHNOLOGY,[OFFICE SUPPLIES])
) AS NEW_TABLE;


-- Section C: MERGE / UPSERT patterns (practice tables)
-- --------------------------------------------------------
----------------------------------------------------------------------------

--Business Requirement 71 ⭐⭐⭐

CREATE TABLE CUSTOMER_MASTER
(
    CUSTOMER_ID INT PRIMARY KEY,
    CUSTOMER_NAME VARCHAR(50),
    CITY VARCHAR(30)
);

INSERT INTO CUSTOMER_MASTER
VALUES
(1,'Harsh','Bangalore'),
(2,'Rahul','Delhi'),
(3,'Amit','Mumbai');

CREATE TABLE CUSTOMER_NEW
(
    CUSTOMER_ID INT,
    CUSTOMER_NAME VARCHAR(50),
    CITY VARCHAR(30)
);

INSERT INTO CUSTOMER_NEW
VALUES
(2,'Rahul','Pune'),
(3,'Amit','Mumbai'),
(4,'Priya','Chennai');

SELECT * FROM CUSTOMER_MASTER;
SELECT * FROM CUSTOMER_NEW;

-- Challenge 1 (No MERGE Yet)
--Using only UPDATE and INSERT, make CUSTOMER_MASTER look like this:
--Customer_ID	Name	City
--1	Harsh	Bangalore
--2	Rahul	Pune
--3	Amit	Mumbai
--4	Priya	Chennai
--Rules:
--Update Rahul's city from Delhi to Pune.
--Amit should remain unchanged.
--Insert Priya because she doesn't exist.
--Do this without using MERGE.


INSERT INTO CUSTOMER_MASTER 
SELECT CUSTOMER_ID, CUSTOMER_NAME, CITY FROM CUSTOMER_NEW
WHERE CUSTOMER_ID NOT IN (SELECT CUSTOMER_ID FROM CUSTOMER_MASTER)

UPDATE CUSTOMER_MASTER 
SET CUSTOMER_NAME = N.CUSTOMER_NAME,
	 CITY = N.CITY
	 FROM CUSTOMER_MASTER M
	 JOIN CUSTOMER_NEW N ON M.CUSTOMER_ID = N.CUSTOMER_ID

SELECT * FROM CUSTOMER_MASTER;

----------------------------------------------------------------------

--Challenge 72 ⭐⭐⭐
-- WE WILL SOLVE SAME PROBLEM LIKE ABOVE BUT HERE WE WILL USE MERGE AND BEFORE THAT WE WILL DELETE BOTH THE TABLES

DELETE CUSTOMER_MASTER;

DELETE CUSTOMER_NEW;

-- FROM ABOVE QUERY WE ARE INSERTING DATA AGAIN 

MERGE CUSTOMER_MASTER AS TARGET
USING CUSTOMER_NEW  AS SOURCE
ON TARGET.CUSTOMER_ID = SOURCE.CUSTOMER_ID

WHEN MATCHED THEN
	UPDATE
	SET TARGET.CUSTOMER_NAME = SOURCE.CUSTOMER_NAME,
		TARGET.CITY = SOURCE.CITY

WHEN NOT MATCHED THEN 
	INSERT (CUSTOMER_ID, CUSTOMER_NAME, CITY)
	VALUES (SOURCE.CUSTOMER_ID, SOURCE.CUSTOMER_NAME, SOURCE.CITY)

WHEN NOT MATCHED BY SOURCE THEN 
	DELETE;

SELECT * FROM CUSTOMER_MASTER;

--Business Requirement 72 ⭐⭐⭐⭐
--Your current MERGE updates every matched row, even when nothing changed.
--Can you improve it so that only rows with actual changes are updated?
--For example, Rahul (Delhi → Pune) should be updated, but Amit (Mumbai → Mumbai) should not.
--Hint: SQL Server allows you to add an extra condition to the WHEN MATCHED clause.
--Try to think about what that condition would look like before searching. 
--This is a very common optimization in production MERGE statements.

-- FOR DOING ABOVE REQUIREMENT I NEED TO TRUNCATE THE TABLE

TRUNCATE TABLE CUSTOMER_NEW;

TRUNCATE TABLE CUSTOMER_MASTER;

-- NOW I AM INSERTING AGAIN SAME DATA FROM ABOVE QUERY

MERGE CUSTOMER_MASTER AS TARGET
USING CUSTOMER_NEW AS SOURCE
ON TARGET.CUSTOMER_ID = SOURCE.CUSTOMER_ID

WHEN MATCHED AND (TARGET.CUSTOMER_NAME<>SOURCE.CUSTOMER_NAME OR TARGET.CITY<>SOURCE.CITY)
THEN
UPDATE 
	SET TARGET.CUSTOMER_NAME = SOURCE.CUSTOMER_NAME,
		TARGET.CITY = SOURCE.CITY

WHEN NOT MATCHED THEN
INSERT
	(CUSTOMER_ID, CUSTOMER_NAME, CITY)
VALUES
	(SOURCE.CUSTOMER_ID, SOURCE.CUSTOMER_NAME, SOURCE.CITY)
WHEN NOT MATCHED BY SOURCE THEN
DELETE;

SELECT * FROM CUSTOMER_MASTER;

--⭐ Business Requirement 73 & 74 (Real Company Scenario)
--Let's make it more realistic.
--Suppose the company says:
--"Never delete customer records. If a customer disappears from the new file, mark them as inactive instead."
-- GIVE THE OUTPUT WHAT ACTION HAS BEEN PERFORMED....

-- DELETED CUSTOMER_MASTER ROWS

ALTER TABLE CUSTOMER_MASTER
ADD STATUS VARCHAR(15);

INSERT INTO CUSTOMER_MASTER
VALUES
(1,'Harsh','Bangalore','ACTIVE'),
(2,'Rahul','Delhi','ACTIVE'),
(3,'Amit','Mumbai','ACTIVE');

SELECT * FROM CUSTOMER_MASTER;

 MERGE CUSTOMER_MASTER AS TARGET
 USING CUSTOMER_NEW AS SOURCE 
 ON TARGET.CUSTOMER_ID = SOURCE.CUSTOMER_ID

 WHEN MATCHED AND (TARGET.CUSTOMER_NAME<>SOURCE.CUSTOMER_NAME OR TARGET.CITY<>SOURCE.CITY) THEN
 UPDATE 
	SET TARGET.CUSTOMER_NAME = SOURCE.CUSTOMER_NAME,
		TARGET.CITY = SOURCE.CITY
WHEN NOT MATCHED THEN
INSERT
	(CUSTOMER_ID, CUSTOMER_NAME, CITY,STATUS)
VALUES
	(SOURCE.CUSTOMER_ID, SOURCE.CUSTOMER_NAME, SOURCE.CITY,'ACTIVE')
WHEN NOT MATCHED BY SOURCE THEN
UPDATE 
	SET TARGET.STATUS = 'INACTIVE'
OUTPUT
    $ACTION AS ACTION_PERFORMED,
    INSERTED.CUSTOMER_ID,
    INSERTED.CUSTOMER_NAME,
    INSERTED.CITY,
    INSERTED.STATUS;

---------------------------------------------------------------------------

-- Section D: Temporary Tables vs Table Variables
-- --------------------------------------------------------

--TEMPORARY TABLE VS TABLE VARIABLES

-- CREATING A TEMPORARY TABLE - #THIS SIGN IF OF TEMPORARY TABLE

-- NOW WE WILL TEST FOR GLOBAL TEMPORARY TABLE FOR THAT WE NEED TO USE - ##

-- NOW WE LEARN ABOUT TABLE VARIABLE - @ - IT WORKS ONLY WHEN EVERYTHING TOGETHER IS GETTING EXECUTED
-- EXISTS ONLY FOR THE CURRENT BATCH - @

DECLARE  @EMPLOYEE TABLE
(
    EMP_ID INT,
    EMP_NAME VARCHAR(50),
    SALARY INT
);

INSERT INTO @EMPLOYEE
VALUES
(1,'Harsh',50000),
(2,'Rahul',60000),
(3,'Amit',55000);

SELECT * FROM @EMPLOYEE;

DECLARE @EMPLOYEE TABLE
(
    EMP_ID INT PRIMARY KEY,
    EMP_NAME VARCHAR(50),
    SALARY INT
);

------------------------------------------------------------------------

-- Section E: Dynamic SQL
-- --------------------------------------------------------

--DYNAMIC SQL

DECLARE @STATE VARCHAR(50) = 'TEXAS';

DECLARE @SQL AS NVARCHAR(MAX);

SET @SQL = 'SELECT * FROM ORDER_DATA WHERE STATE = ''' + @STATE +'''';
PRINT @SQL;
EXEC (@SQL);

SELECT * FROM ORDER_DATA;

--Question:
--Why do you think companies use Dynamic SQL instead of writing separate queries for every state?

--"I use Dynamic SQL when the SQL statement itself must change at runtime, such as dynamic table names, 
--column names, optional filters, or dynamic reports. If only parameter values change, 
--I prefer parameterized queries instead of Dynamic SQL."

DECLARE @STATE VARCHAR(50) = 'CALIFORNIA';
DECLARE @TEMP_TABLE AS NVARCHAR(MAX);

SET @TEMP_TABLE = N'SELECT * FROM ORDER_DATA WHERE STATE = @STATE'
PRINT @TEMP_TABLE

EXEC SP_EXECUTESQL @TEMP_TABLE, N'@STATE VARCHAR(50)', @STATE = @STATE;

--Interview Question ⭐⭐⭐⭐⭐
--When should you use EXEC() and when should you use sp_executesql?
--A good interview answer is:
--Use EXEC() for simple dynamic SQL when no parameters are needed.
--Use sp_executesql when your dynamic SQL includes user-supplied values or parameters 
--because it is safer (helps prevent SQL injection) and can improve execution plan reuse.