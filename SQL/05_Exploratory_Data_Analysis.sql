
-- ==========================================================
-- 05. EXPLORATORY DATA ANALYSIS
-- ==========================================================

SELECT COUNT(*) FROM SAMPLE_SUPERSTORE; -- CHECKING TOTAL ROWS

SELECT TOP 10 * FROM SAMPLE_SUPERSTORE; -- CHECKING FIRST 10 ROWS

--CHECKING How many columns are there? :1

SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'SAMPLE_SUPERSTORE';

-- SEARCHING FOR Minimum Order Date and Maximum Order Date :2

select max(order_date) from sample_superstore;

select min(order_date) from sample_superstore;

-- Finding How many unique customers? :3

select count(distinct customer_id) from sample_superstore; 

-- finding how many unique products are there :4

select count(distinct product_id) from sample_superstore;

-- finding how many unique orders :5

SELECT COUNT(DISTINCT ORDER_ID) FROM SAMPLE_SUPERSTORE;

SELECT *
FROM INFORMATION_SCHEMA.TABLES;

----------------------------------------------

--How many unique Cities? - 
SELECT COUNT(DISTINCT CITY ) FROM SAMPLE_SUPERSTORE;  -- OUTPUT - 531

--How many unique States?

SELECT COUNT(DISTINCT STATE) FROM SAMPLE_SUPERSTORE; -- OUTPUT - 49

-- HOW MANY UNNIQUE REGIONS

SELECT COUNT(DISTINCT REGION) FROM SAMPLE_SUPERSTORE; -- OUTPUT - 4

-- How many unique Categories?

SELECT COUNT (DISTINCT CATEGORY) FROM SAMPLE_SUPERSTORE; -- OUTPUT - 3

--How many unique Sub-Categories?

SELECT COUNT (DISTINCT SUB_CATEGORY) FROM SAMPLE_SUPERSTORE; -- OUTPUT - 17
