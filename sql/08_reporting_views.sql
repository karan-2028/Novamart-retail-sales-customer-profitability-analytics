-- ============================================================================
-- Phase 5: Reusable SQL Reporting Views (Local MySQL & Aiven Cloud MySQL)
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- Purpose: Power automated Google Apps Script JDBC reporting tabs with
--          consistent, centralized business metric definitions.
-- ============================================================================

USE novamart_db;

-- ----------------------------------------------------------------------------
-- 1. vw_kpi_summary -> Google Sheet tab: "KPI Summary"
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_kpi_summary AS
SELECT
    ROUND(SUM(Sales), 2)                              AS Total_Sales,
    ROUND(SUM(Profit), 2)                             AS Total_Profit,
    COUNT(DISTINCT `Order ID`)                        AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                     AS Total_Customers,
    SUM(Quantity)                                     AS Total_Quantity,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS AOV,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2)        AS Profit_Margin_Percent
FROM sales_data;

-- ----------------------------------------------------------------------------
-- 2. vw_monthly_performance -> Google Sheet tab: "Monthly Performance" (48 rows)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_performance AS
SELECT
    DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m') AS Sales_Month,
    SUM(Sales)                                                  AS Monthly_Sales,
    SUM(Profit)                                                 AS Monthly_Profit,
    COUNT(DISTINCT `Order ID`)                                  AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                               AS Total_Customers,
    SUM(Quantity)                                               AS Total_Quantity,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2)       AS Profit_Margin_Percent
FROM sales_data
GROUP BY DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m')
ORDER BY Sales_Month;

-- ----------------------------------------------------------------------------
-- 3. vw_category_performance -> Google Sheet tab: "Category Performance" (3 rows)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    Category,
    ROUND(SUM(Sales), 2)                                  AS Total_Sales,
    ROUND(SUM(Profit), 2)                                 AS Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS Profit_Margin_Percent,
    COUNT(DISTINCT `Order ID`)                            AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                         AS Total_Customers,
    SUM(Quantity)                                         AS Total_Quantity
FROM sales_data
GROUP BY Category;

-- ----------------------------------------------------------------------------
-- 4. vw_regional_performance -> Google Sheet tab: "Regional Performance" (4 rows)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_regional_performance AS
SELECT
    Region,
    ROUND(SUM(Sales), 2)                                  AS Total_Sales,
    ROUND(SUM(Profit), 2)                                 AS Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100, 2) AS Profit_Margin_Percent,
    COUNT(DISTINCT `Order ID`)                            AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                         AS Total_Customers,
    SUM(Quantity)                                         AS Total_Quantity
FROM sales_data
GROUP BY Region;

-- ----------------------------------------------------------------------------
-- 5. vw_product_performance -> Google Sheet tab: "Product Performance" (1,894 rows)
-- Note: Uses ROW_NUMBER() with deterministic tie-breaker (`Product ID` ASC)
--       so Sales_Rank runs cleanly 1..1894 for Apps Script validation.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    `Product ID`,
    `Product Name`,
    Category,
    `Sub-Category`,
    SUM(Sales)                                                   AS Total_Sales,
    SUM(Profit)                                                  AS Total_Profit,
    (SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100                  AS Profit_Margin_Percent,
    COUNT(DISTINCT `Order ID`)                                   AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                                AS Total_Customers,
    SUM(Quantity)                                                AS Total_Quantity,
    ROW_NUMBER() OVER (ORDER BY SUM(Sales) DESC, `Product ID`)   AS Sales_Rank,
    ROW_NUMBER() OVER (ORDER BY SUM(Profit) DESC, `Product ID`)  AS Profit_Rank
FROM sales_data
GROUP BY `Product ID`, `Product Name`, Category, `Sub-Category`;

-- ----------------------------------------------------------------------------
-- 6. vw_customer_performance -> Google Sheet tab: "Customer Performance" (793 rows)
-- Note: Customer_Value_Tier rules:
--       High Value     : Total_Sales >= 10,000
--       Medium Value   : 5,000 <= Total_Sales < 10,000
--       Standard Value : Total_Sales < 5,000
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_customer_performance AS
SELECT
    `Customer ID`,
    `Customer Name`,
    Segment,
    COUNT(DISTINCT `Order ID`)                                   AS Total_Orders,
    SUM(Sales)                                                   AS Total_Sales,
    SUM(Profit)                                                  AS Total_Profit,
    SUM(Quantity)                                                AS Total_Quantity,
    (SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100                  AS Profit_Margin_Percent,
    ROW_NUMBER() OVER (ORDER BY SUM(Sales) DESC, `Customer ID`)  AS Sales_Rank,
    ROW_NUMBER() OVER (ORDER BY SUM(Profit) DESC, `Customer ID`) AS Profit_Rank,
    CASE
        WHEN SUM(Sales) >= 10000 THEN 'High Value'
        WHEN SUM(Sales) >= 5000  THEN 'Medium Value'
        ELSE 'Standard Value'
    END AS Customer_Value_Tier
FROM sales_data
GROUP BY `Customer ID`, `Customer Name`, Segment;
