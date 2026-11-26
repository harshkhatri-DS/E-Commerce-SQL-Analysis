
-- ==========================================================
-- 04. DATA CLEANING
-- ==========================================================

-- 4.1 Checking for NULL values in key columns
-- --------------------------------------------------------
--How many records have:
--Profit IS NULL

SELECT * FROM SAMPLE_SUPERSTORE
WHERE PROFIT IS NULL; -- 1ST APPROACH

SELECT COUNT(*) FROM SAMPLE_SUPERSTORE WHERE PROFIT IS NULL; -- 2ND APPROACH - OUTPUT IS 1

-- HOW MANY RECORDS HAVE:
-- SALES IS NULL

SELECT COUNT(*) FROM SAMPLE_SUPERSTORE WHERE SALES IS NULL; -- OUTPUT - 0

--How many records have:
--Customer_Name IS NULL

SELECT COUNT(*) FROM SAMPLE_SUPERSTORE
WHERE CUSTOMER_NAME IS NULL; -- OUTPUT - 0

-- find all distinct Ship Modes?

SELECT DISTINCT SHIP_MODE FROM SAMPLE_SUPERSTORE;


-- 4.2 Checking for duplicate PRODUCT_ID records
-- The raw file had more distinct (Product, Category, Sub-Category, Name)
-- combinations than distinct PRODUCT_IDs, meaning the same product ID
-- was reused across slightly different rows. Investigated below before
-- deciding how to de-duplicate during the load step (03_Data_Import.sql).
-- --------------------------------------------------------
-- INSERTING THE DATA INTO PRODUCT TABLE AFTER INVESTING FEW THINGS

SELECT DISTINCT PRODUCT_ID FROM Sample_Superstore; --1862 TOTAL ROWS

SELECT DISTINCT PRODUCT_ID, CATEGORY, Sub_Category, Product_Name FROM Sample_Superstore; --1894 ROWS

-- FINDING OUT WHAT ARE THE DUPLICATES WITHOUT CREATING A TABLE

CREATE VIEW FINDING_PROD_DUPLICATE 
AS
	SELECT DISTINCT PRODUCT_ID, CATEGORY, Sub_Category, Product_Name FROM Sample_Superstore;

SELECT * FROM FINDING_PROD_DUPLICATE;

SELECT DISTINCT PRODUCT_ID,  COUNT(PRODUCT_ID) AS 'DUPPLICATE'
FROM FINDING_PROD_DUPLICATE
GROUP BY PRODUCT_ID 
HAVING COUNT(PRODUCT_ID) > 1
ORDER BY COUNT(PRODUCT_ID) DESC;

SELECT * FROM FINDING_PROD_DUPLICATE
WHERE PRODUCT_ID IN (SELECT PRODUCT_ID FROM FINDING_PROD_DUPLICATE GROUP BY PRODUCT_ID HAVING COUNT(PRODUCT_ID) >1);
