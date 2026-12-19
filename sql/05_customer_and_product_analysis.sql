-- ============================================================================
-- Phase 4.4 & 4.5: Customer and Product Performance Analysis
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- ============================================================================

USE novamart_db;

-- ============================================================================
-- PHASE 4.4: CUSTOMER PERFORMANCE ANALYSIS
-- ============================================================================

-- 4.4.1 — Total Unique Customers
-- Business Question: How many unique customers purchased from NovaMart?
-- Verified Result: 793
SELECT
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM sales_data;

-- 4.4.2 — Top 10 Customers by Sales
-- Business Question: Which 10 customers generate the highest total revenue?
SELECT
    `Customer ID`,
    `Customer Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Sales DESC
LIMIT 10;

-- 4.4.3 — Top 10 Customers by Profit
-- Business Question: Which 10 customers contribute the highest total profit?
SELECT
    `Customer ID`,
    `Customer Name`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Profit DESC
LIMIT 10;

-- 4.4.4 — Customers with the Most Orders
-- Business Question: Which customers place orders most frequently?
SELECT
    `Customer ID`,
    `Customer Name`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_data
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Orders DESC
LIMIT 10;

-- 4.4.5 — Average Revenue per Customer & Repeat vs. One-Time Customer Split
-- Business Question: How much does an average customer spend and how many return?
-- Verified Results: 781 repeat customers (98.49%) | 12 one-time customers (1.51%)
SELECT
    ROUND(SUM(Sales) / COUNT(DISTINCT `Customer ID`), 2) AS Avg_Revenue_Per_Customer
FROM sales_data;

WITH customer_orders AS (
    SELECT
        `Customer ID`,
        COUNT(DISTINCT `Order ID`) AS Order_Count
    FROM sales_data
    GROUP BY `Customer ID`
)
SELECT
    CASE
        WHEN Order_Count > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS Customer_Type,
    COUNT(*)                                       AS Customer_Count,
    ROUND((COUNT(*) / SUM(COUNT(*)) OVER()) * 100, 2) AS Share_Percent
FROM customer_orders
GROUP BY Customer_Type;

-- 4.4.6 — Customer Segment Performance
-- Business Question: Which customer segment performs best in sales and profit?
SELECT
    Segment,
    COUNT(DISTINCT `Customer ID`)              AS Customers,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY Segment
ORDER BY Total_Sales DESC;

-- 4.4.7 — Customer Lifetime Summary
-- Business Question: Which customers perform strongest across orders, sales, and profit?
SELECT
    `Customer ID`,
    `Customer Name`,
    COUNT(DISTINCT `Order ID`) AS Orders,
    ROUND(SUM(Sales), 2)       AS Total_Sales,
    ROUND(SUM(Profit), 2)      AS Total_Profit
FROM sales_data
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Profit DESC, Total_Sales DESC;

-- ============================================================================
-- PHASE 4.5: PRODUCT PERFORMANCE ANALYSIS
-- ============================================================================

-- 4.5.1 — Product-wise Sales
-- Business Question: Which individual products generate the highest sales revenue?
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM sales_data
GROUP BY `Product ID`, `Product Name`
ORDER BY Total_Sales DESC;

-- 4.5.2 — Product-wise Profit
-- Business Question: Which individual products generate the highest profit?
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data
GROUP BY `Product ID`, `Product Name`
ORDER BY Total_Profit DESC;

-- 4.5.3 — Most Frequently Sold Products (by Line Transactions)
-- Business Question: Which products appear most frequently across order lines?
SELECT
    `Product ID`,
    `Product Name`,
    COUNT(*) AS Transaction_Count
FROM sales_data
GROUP BY `Product ID`, `Product Name`
ORDER BY Transaction_Count DESC
LIMIT 10;

-- 4.5.4 — Best-Selling Products by Quantity
-- Business Question: Which products have sold the highest number of units?
SELECT
    `Product ID`,
    `Product Name`,
    SUM(Quantity) AS Total_Quantity_Sold
FROM sales_data
GROUP BY `Product ID`, `Product Name`
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- 4.5.5 — Product Performance Matrix
-- Business Question: Which products perform well in both sales and profit vs. require attention?
WITH product_summary AS (
    SELECT
        `Product ID`,
        `Product Name`,
        SUM(Sales)  AS Total_Sales,
        SUM(Profit) AS Total_Profit
    FROM sales_data
    GROUP BY `Product ID`, `Product Name`
)
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(Total_Sales, 2)  AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    CASE
        WHEN Total_Sales >= 5000 AND Total_Profit > 0  THEN 'High Sales - Profitable'
        WHEN Total_Sales >= 5000 AND Total_Profit <= 0 THEN 'High Sales - Low/Negative Profit'
        WHEN Total_Sales < 5000  AND Total_Profit > 0  THEN 'Low Sales - Profitable'
        ELSE 'Low Sales - Low/Negative Profit'
    END AS Product_Performance
FROM product_summary
ORDER BY Total_Sales DESC;

-- 4.5.6 — Category & Sub-Category Product Contribution
SELECT
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2)  AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity)         AS Total_Quantity
FROM sales_data
GROUP BY Category, `Sub-Category`
ORDER BY Total_Sales DESC;

-- 4.5.7 — Product Ranking Using Window Functions
-- Compares RANK(), DENSE_RANK(), and ROW_NUMBER() across product sales
WITH product_sales AS (
    SELECT
        `Product ID`,
        `Product Name`,
        SUM(Sales) AS Total_Sales
    FROM sales_data
    GROUP BY `Product ID`, `Product Name`
)
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(Total_Sales, 2)                               AS Total_Sales,
    RANK() OVER (ORDER BY Total_Sales DESC)             AS Sales_Rank,
    DENSE_RANK() OVER (ORDER BY Total_Sales DESC)       AS Sales_Dense_Rank,
    ROW_NUMBER() OVER (ORDER BY Total_Sales DESC)       AS Sales_Row_Number
FROM product_sales
ORDER BY Sales_Row_Number;
