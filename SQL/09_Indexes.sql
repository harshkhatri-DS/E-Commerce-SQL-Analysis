
-- ==========================================================
-- 09. INDEXES
-- ==========================================================

-- INDEXES

----------------------------------------------------------------

--Business Requirement 58 ⭐⭐
--Create a clustered index on SALE(SALE_ID).
--Explain why SQL Server already has one if SALE_ID is the primary key.

CREATE CLUSTERED INDEX ON_SALE_ID
ON SALE(SALE_ID);

---------------------------------------------------------------------

--Business Requirement 59 ⭐⭐⭐
--Create a non-clustered index on ORDER_ID.
--Test a query before and after creating the index.

--BEFORE CREATING AN INDEX

SELECT * FROM ORDER_DATA
WHERE ORDER_ID IN ('CA-2014-100328', 'CA-2014-101147', 'US-2017-169502');

CREATE NONCLUSTERED INDEX ON_ORDER_ID
ON ORDER_DATA(ORDER_ID);

SELECT * FROM ORDER_DATA
WHERE ORDER_ID IN ('CA-2014-100328', 'CA-2014-101147', 'US-2017-169502');

------------------------------------------------------------

--Business Requirement 60 ⭐⭐⭐⭐
--Create a composite index on:
--(Customer_ID, Order_Date)
--Explain why column order matters.

SELECT * FROM ORDER_DATA
WHERE CUSTOMER_ID = 'DB-13360' AND ORDER_DATE = '2014-11-19';
-- RUN ABOVE QUERY BEFORE INDEX

CREATE NONCLUSTERED INDEX ON_CUSTOMER_ID_ORDER_DATE
ON ORDER_DATA(CUSTOMER_ID, ORDER_DATE);

SELECT * FROM ORDER_DATA
WHERE CUSTOMER_ID = 'DB-13360' AND ORDER_DATE = '2014-11-19';


-----------------------------------------------------------------------


--Business Requirement 62 ⭐⭐⭐⭐⭐
--Manager says:
--"This query takes 20 seconds."
--Optimize it.
--Don't change the output.
--Only make it faster.

SELECT
    C.Customer_Name,
    P.Product_Name,
    S.Sales,
    O.Order_Date
FROM CUSTOMER C
INNER JOIN ORDER_DATA O
ON C.Customer_ID = O.Customer_ID
INNER JOIN SALE S
ON O.Order_ID = S.Order_ID
INNER JOIN PROD P
ON S.Product_ID = P.Product_ID
WHERE YEAR(O.Order_Date)=2017
AND P.Category='Technology';

CREATE NONCLUSTERED INDEX ON_PRODUCT_ID_ORDER_ID_SALES
ON SALE (PRODUCT_ID, ORDER_ID, SALES);

DROP INDEX ON_PRODUCT_ID_ORDER_ID_SALES ON SALE;

CREATE NONCLUSTERED INDEX ON_PRODUCT_ID_ORDER_ID_SALES
ON SALE (PRODUCT_ID, ORDER_ID);
-- REMOVED SALES BECAUSE NO USE OF THAT 

--NOW CREATING ONE MORE INDEX ON PROD TABLE

CREATE NONCLUSTERED INDEX ON_PRODUCT_ID_CATEGORY
ON PROD(CATEGORY, PRODUCT_ID);

-- NOW I WILL MAKE SOME CHANGES IN QUERY - 

SELECT
    C.Customer_Name,
    P.Product_Name,
    S.Sales,
    O.Order_Date
FROM CUSTOMER C
INNER JOIN ORDER_DATA O
ON C.Customer_ID = O.Customer_ID
INNER JOIN SALE S
ON O.Order_ID = S.Order_ID
INNER JOIN PROD P
ON S.Product_ID = P.Product_ID
WHERE O.ORDER_DATE >= '01 JAN 2017' AND O.ORDER_DATE <= '31 DEC 2017'
AND P.Category='Technology';

------------------------------------------

