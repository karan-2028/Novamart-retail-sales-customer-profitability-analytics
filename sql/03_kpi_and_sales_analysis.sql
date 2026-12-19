-- ============================================================================
-- Phase 4.1 & 4.2: Core Business KPIs and Sales Breakdown Analysis
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- ============================================================================

USE novamart_db;

-- ============================================================================
-- PHASE 4.1: CORE BUSINESS KPIs
-- ============================================================================

-- 4.1.1 — Total Sales
-- Business Question: How much total revenue did NovaMart generate?
-- Verified Result: 2,297,200.86
SELECT
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data;

-- 4.1.2 — Total Profit
-- Business Question: How much total profit did NovaMart generate?
-- Verified Result: 286,397.02
SELECT
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data;

-- 4.1.3 — Total Unique Orders
-- Business Question: How many unique orders did NovaMart receive?
-- Verified Result: 5,009
SELECT
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_data;

-- 4.1.4 — Total Unique Customers & Average Revenue per Customer
-- Business Question: How many unique customers are represented and what is avg revenue per customer?
-- Verified Result: 793 customers | 2,896.85 per customer
SELECT
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Customer ID`), 2) AS Revenue_Per_Customer
FROM sales_data;

-- 4.1.5 — Total Units Sold
-- Business Question: How many product units were sold across all transaction records?
-- Verified Result: 37,873
SELECT
    SUM(Quantity) AS Total_Quantity
FROM sales_data;

-- 4.1.6 — Consolidated Executive KPI Summary (incl. AOV & Overall Profit Margin)
-- Verified Results: AOV = 458.61 | Profit Margin = 12.47%
SELECT
    ROUND(SUM(Sales), 2)                                     AS Total_Sales,
    ROUND(SUM(Profit), 2)                                    AS Total_Profit,
    COUNT(DISTINCT `Order ID`)                               AS Total_Orders,
    COUNT(DISTINCT `Customer ID`)                            AS Total_Customers,
    SUM(Quantity)                                            AS Total_Quantity,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2)        AS Average_Order_Value,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2)               AS Profit_Margin_Percent
FROM sales_data;

-- ============================================================================
-- PHASE 4.2: SALES & CATEGORY BREAKDOWN ANALYSIS
-- ============================================================================

-- 4.2.1 — Sales by Product Category
-- Business Question: Which product category contributes the most sales revenue?
SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY Category
ORDER BY Total_Sales DESC;

-- 4.2.2 — Sales by Sub-Category
-- Business Question: Which sub-categories generate the highest sales revenue?
SELECT
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY `Sub-Category`
ORDER BY Total_Sales DESC;

-- 4.2.3 — Sales by Region
-- Business Question: Which geographical region generates the highest sales revenue?
SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY Region
ORDER BY Total_Sales DESC;

-- 4.2.4 — Sales by State
-- Business Question: Which states generate the highest and lowest sales?
SELECT
    State,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY State
ORDER BY Total_Sales DESC;

-- 4.2.5 — Top 10 Products by Sales
-- Business Question: Which 10 individual products generate the highest sales revenue?
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY `Product ID`, `Product Name`
ORDER BY Total_Sales DESC
LIMIT 10;

-- 4.2.6 — Sales by Customer Segment
-- Business Question: Which customer segment generates the most sales revenue?
SELECT
    Segment,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY Segment
ORDER BY Total_Sales DESC;

-- 4.2.7 — Average Order Value (AOV)
-- Business Question: How much revenue does NovaMart generate on average per unique order?
SELECT
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS Average_Order_Value
FROM sales_data;
