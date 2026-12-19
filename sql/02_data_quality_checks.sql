-- ============================================================================
-- Phase 3: Data Understanding & Data Quality Checks
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- Purpose: Validate dataset completeness, grain, uniqueness, date parsing,
--          and numeric sanity prior to business KPI analysis.
-- ============================================================================

USE novamart_db;

-- ----------------------------------------------------------------------------
-- 3.1 Dataset Size & Grain Overview
-- Expected: 9,994 rows, 9,994 unique Row IDs, 5,009 unique Orders,
--           793 unique Customers, 1,862 distinct Product IDs
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                       AS Total_Rows,
    COUNT(DISTINCT `Row ID`)                       AS Unique_Row_IDs,
    COUNT(DISTINCT `Order ID`)                     AS Unique_Orders,
    COUNT(DISTINCT `Customer ID`)                  AS Unique_Customers,
    COUNT(DISTINCT `Product ID`)                   AS Unique_Product_IDs,
    COUNT(DISTINCT CONCAT(`Product ID`, '|', `Product Name`)) AS Unique_Product_Pairs
FROM sales_data;

-- ----------------------------------------------------------------------------
-- 3.2 Missing / Null Value Audit Across All 21 Columns
-- Expected: 0 missing values in every column
-- ----------------------------------------------------------------------------
SELECT
    SUM(`Row ID` IS NULL)                                              AS Null_Row_ID,
    SUM(`Order ID` IS NULL OR TRIM(`Order ID`) = '')                   AS Null_Order_ID,
    SUM(`Order Date` IS NULL OR TRIM(`Order Date`) = '')               AS Null_Order_Date,
    SUM(`Ship Date` IS NULL OR TRIM(`Ship Date`) = '')                 AS Null_Ship_Date,
    SUM(`Ship Mode` IS NULL OR TRIM(`Ship Mode`) = '')                 AS Null_Ship_Mode,
    SUM(`Customer ID` IS NULL OR TRIM(`Customer ID`) = '')             AS Null_Customer_ID,
    SUM(`Customer Name` IS NULL OR TRIM(`Customer Name`) = '')         AS Null_Customer_Name,
    SUM(`Segment` IS NULL OR TRIM(`Segment`) = '')                     AS Null_Segment,
    SUM(`Country` IS NULL OR TRIM(`Country`) = '')                     AS Null_Country,
    SUM(`City` IS NULL OR TRIM(`City`) = '')                           AS Null_City,
    SUM(`State` IS NULL OR TRIM(`State`) = '')                         AS Null_State,
    SUM(`Postal Code` IS NULL)                                         AS Null_Postal_Code,
    SUM(`Region` IS NULL OR TRIM(`Region`) = '')                       AS Null_Region,
    SUM(`Product ID` IS NULL OR TRIM(`Product ID`) = '')               AS Null_Product_ID,
    SUM(`Category` IS NULL OR TRIM(`Category`) = '')                   AS Null_Category,
    SUM(`Sub-Category` IS NULL OR TRIM(`Sub-Category`) = '')           AS Null_Sub_Category,
    SUM(`Product Name` IS NULL OR TRIM(`Product Name`) = '')           AS Null_Product_Name,
    SUM(`Sales` IS NULL)                                               AS Null_Sales,
    SUM(`Quantity` IS NULL)                                            AS Null_Quantity,
    SUM(`Discount` IS NULL)                                            AS Null_Discount,
    SUM(`Profit` IS NULL)                                              AS Null_Profit
FROM sales_data;

-- ----------------------------------------------------------------------------
-- 3.3 Duplicate Record Audit
-- Check both primary key duplicates and composite order-line duplicates
-- ----------------------------------------------------------------------------
SELECT
    `Row ID`,
    COUNT(*) AS Occurrences
FROM sales_data
GROUP BY `Row ID`
HAVING COUNT(*) > 1;

SELECT
    `Order ID`, `Order Date`, `Ship Date`, `Ship Mode`,
    `Customer ID`, `Product ID`, `Sales`, `Quantity`, `Discount`, `Profit`,
    COUNT(*) AS Duplicate_Count
FROM sales_data
GROUP BY
    `Order ID`, `Order Date`, `Ship Date`, `Ship Mode`,
    `Customer ID`, `Product ID`, `Sales`, `Quantity`, `Discount`, `Profit`
HAVING COUNT(*) > 1;

-- ----------------------------------------------------------------------------
-- 3.4 Date Parsing & Historical Coverage Check
-- Validates that every text date parses cleanly using YYYY-MM-DD format
-- Expected: 0 parse failures, 2014-01-01 to 2017-12-31, 48 distinct months
-- ----------------------------------------------------------------------------
SELECT
    SUM(STR_TO_DATE(`Order Date`, '%Y-%m-%d') IS NULL)                         AS Unparsed_Order_Dates,
    SUM(STR_TO_DATE(`Ship Date`, '%Y-%m-%d') IS NULL)                          AS Unparsed_Ship_Dates,
    MIN(STR_TO_DATE(`Order Date`, '%Y-%m-%d'))                                 AS Min_Order_Date,
    MAX(STR_TO_DATE(`Order Date`, '%Y-%m-%d'))                                 AS Max_Order_Date,
    COUNT(DISTINCT DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m')) AS Distinct_Months
FROM sales_data;

-- ----------------------------------------------------------------------------
-- 3.5 Numeric Range & Business Domain Sanity Check
-- ----------------------------------------------------------------------------
SELECT
    ROUND(MIN(Sales), 4)    AS Min_Sales,
    ROUND(MAX(Sales), 4)    AS Max_Sales,
    MIN(Quantity)           AS Min_Quantity,
    MAX(Quantity)           AS Max_Quantity,
    MIN(Discount)           AS Min_Discount,
    MAX(Discount)           AS Max_Discount,
    ROUND(MIN(Profit), 4)   AS Min_Profit,
    ROUND(MAX(Profit), 4)   AS Max_Profit,
    SUM(Profit < 0)         AS Loss_Making_Rows,
    SUM(Sales <= 0)         AS Non_Positive_Sales_Rows
FROM sales_data;
