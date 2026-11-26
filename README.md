# E-Commerce Sales Analysis using SQL

## Project Overview
This project analyzes the **Sample Superstore** e-commerce dataset (9,994 order line items,
2014–2017) using SQL Server. A single flat file was normalized into a relational schema,
cleaned, and then queried to answer real business questions about:

- Sales & Profit performance
- Customers & Segments
- Products & Categories
- Regions & Shipping
- Discounts & Order behavior

The project also demonstrates database design decisions (why the flat file was split into
`CUSTOMER`, `PROD`, `ORDER_DATA`, `SALE`), and a full range of SQL Server features — from
basic filtering to window functions, CTEs, views, stored procedures, triggers, indexing,
and MERGE/upsert logic.

---

## Tools Used
- SQL Server
- SSMS (SQL Server Management Studio)
- Python / Pandas *(used only to export the CSV outputs in `Results/`)*
- Git & GitHub

---

## Dataset
- **Source file:** `Dataset/Sample_Superstore.csv`
- **Rows:** 9,994 order line items
- **Date range:** Jan 2014 – Dec 2017
- **Unique orders:** 5,009
- **Unique customers:** 793
- **Unique products:** 1,862
- **Geography:** 531 cities, 49 states, 4 regions (Central, East, South, West)
- **Categories:** Furniture, Office Supplies, Technology (17 sub-categories)
- **Currency:** USD

The raw file was imported into SQL Server as a single staging table (`SAMPLE_SUPERSTORE`)
and then split into a normalized schema — see `SQL/02_Table_Creation.sql`.

---

## SQL Concepts Covered
- Database & Schema Design (normalization from one flat table into 4 related tables)
- Data Cleaning (NULL checks, duplicate detection & de-duplication with `ROW_NUMBER()`)
- Aggregate Functions, `GROUP BY`, `HAVING`
- String Functions & `CASE WHEN`
- Joins (`INNER`, `LEFT`) across a normalized schema
- Subqueries (simple & correlated) and `EXISTS` / `NOT EXISTS`
- Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `PARTITION BY`)
- CTEs, including a Recursive CTE (employee hierarchy example)
- `PIVOT` / `UNPIVOT`
- Views
- Stored Procedures, Scalar Functions & Triggers
- `MERGE` (UPSERT) patterns, including "soft delete" (mark inactive instead of deleting)
- Temporary Tables vs Table Variables
- Dynamic SQL (`EXEC` vs `sp_executesql`)
- Indexing (clustered, non-clustered, composite) and before/after query performance checks

---

## Business Questions Solved
1. How many orders resulted in a loss, and which products/categories are unprofitable?
2. Which region and state generate the highest sales and profit?
3. Who are the top customers by total sales, and how much of revenue do they drive?
4. Which category earns strong sales but a weak profit margin?
5. What is the monthly sales trend across the four-year period?
6. Which customers have purchased both Furniture and Technology?
7. Which products have never been sold?
8. What is each customer's order gap (days between consecutive orders)?
9. For every region, who are the top 3 customers by sales?
10. How can a customer master table be synced with a new file (update, insert, mark inactive) without deleting history (`MERGE` + soft delete)?

*(70+ individual business requirements are solved end-to-end in `SQL/06_Business_Problems.sql`
and `SQL/07_Advanced_SQL.sql`, each with the original business framing kept as a comment.)*

---

## Project Structure
```
E-Commerce-SQL-Analysis/
│
├── README.md
│
├── Dataset/
│   └── Sample_Superstore.csv
│
├── SQL/
│   ├── 01_Database_Creation.sql
│   ├── 02_Table_Creation.sql
│   ├── 03_Data_Import.sql
│   ├── 04_Data_Cleaning.sql
│   ├── 05_Exploratory_Data_Analysis.sql
│   ├── 06_Business_Problems.sql
│   ├── 07_Advanced_SQL.sql
│   ├── 08_Views_and_Procedures.sql
│   └── 09_Indexes.sql
│
├── Results/
│   └── Query_Outputs/
│       ├── Top_10_Customers.csv
│       ├── Top_10_Products_By_Profit.csv
│       ├── Monthly_Sales.csv
│       ├── Category_Profit.csv
│       ├── Regional_Sales.csv
│       ├── SubCategory_Performance.csv
│       ├── Ship_Mode_Summary.csv
│       └── Customer_Segmentation.csv
│
└── Screenshots/
```

---

## Key Business Insights
- **Technology and Office Supplies drive nearly all profit** — margins of ~17.4% and ~17.0%
  respectively — while **Furniture converts sales into profit at only ~2.5%**, despite
  generating ~$742K in sales, more than Office Supplies.
- **Tables and Bookcases (Furniture sub-categories) are net loss-makers**: Tables lost about
  $17,725 and Bookcases about $3,473 overall, even though Tables alone generated over
  $206,000 in sales — a classic "high revenue, negative margin" red flag for management.
- **West is the strongest region** — highest total sales (~$725K) and highest profit
  (~$108K) — while **South has the lowest total sales** (~$392K) despite reasonable margins.
- **The top 10 customers by sales range from ~$12.1K to ~$25K each** (Sean Miller leads at
  ~$25K), and the top 20 customers account for roughly **11.5% of total revenue** — a
  moderately concentrated customer base, not extreme dependency on a few accounts.
- Dataset-wide totals: **~$2.30M in sales** and **~$286K in profit** (~12.5% blended
  margin) across 5,009 orders.
- Data quality was mostly clean: only 1 record had a NULL `Profit` value and 0 had NULL
  `Sales`/`Customer_Name` — but the **Product dimension had duplicate `PRODUCT_ID`s**
  that had to be resolved with `ROW_NUMBER()` before building the normalized `PROD` table.

---

## Screenshots
*(Add screenshots here after uploading them to the `Screenshots/` folder, for example:)*

```
![Top 10 Customers](Screenshots/04_Top_10_Customers.png)
![Category Profit](Screenshots/05_Category_Profit.png)
```

---

## What This Project Demonstrates (for Data Analyst / Data Scientist / AI & Agentic AI roles)

**For Data Analyst roles**
- Translating vague "management wants to know..." requests into precise SQL — this project
  intentionally kept the original business phrasing as comments above each query, the way
  real stakeholder requests actually arrive.
- Comfort with the full analysis lifecycle: import → clean → model → query → summarize →
  export results for reporting/BI tools.

**For Data Scientist roles**
- Understanding of relational schema design and *why* normalization matters (query
  correctness, avoiding double-counting via `DISTINCT`/`COUNT(DISTINCT ...)`, referential
  integrity) — this is foundational before any feature engineering pulls from a warehouse.
- Window functions and CTEs, which map directly to the kind of groupby/rank/lag logic used
  constantly in feature engineering and cohort analysis in Python/pandas as well.

**For AI Engineer / Agentic AI roles**
- SQL is the most common tool an AI agent calls to answer a data question — knowing how to
  write *correct, unambiguous* SQL (and anticipate edge cases like duplicate keys or NULLs)
  is what makes an agent's generated queries trustworthy rather than silently wrong.
- Stored procedures and parameterized queries (`sp_executesql` vs `EXEC`) shown here are
  directly relevant to designing safe "text-to-SQL" tool calls for an agent — the project
  explicitly reasons about SQL injection risk in `07_Advanced_SQL.sql`.
- Structuring a messy, ad-hoc analysis (2,500+ lines) into a clean, reviewable, documented
  repository is itself a skill agentic AI workflows need: turning exploratory output into a
  maintainable artifact.

---

## Future Improvements
- Power BI / Tableau dashboard on top of `Results/Query_Outputs/`
- Convert repeated business-question patterns into parameterized stored procedures
- Add automated tests validating row counts after each load step
- Query performance benchmarking (execution plans before/after indexing)
