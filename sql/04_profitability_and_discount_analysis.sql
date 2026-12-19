-- ============================================================================
-- Phase 4.3: Profitability & Discount Impact Analysis
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- ============================================================================

USE novamart_db;

-- 4.3.1 — Total Profit Baseline
-- Business Question: How much total profit did NovaMart generate?
SELECT
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data;

-- 4.3.2 — Profit by Product Category
-- Business Question: Which product category generates the highest total profit?
SELECT
    Category,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data
GROUP BY Category
ORDER BY Total_Profit DESC;

-- 4.3.3 — Profit & Margin by Region
-- Business Question: Which region generates the highest profit and margin?
-- Key Finding: West leads (14.94%); Central lags all regions (7.92%) despite higher sales than South.
SELECT
    Region,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY Region
ORDER BY Total_Profit DESC;

-- 4.3.4 — Profit Margin by Product Category
-- Business Question: Which category converts sales into profit most effectively?
-- Key Finding: Technology (17.40%) & Office Supplies (17.04%) vs. Furniture (2.49%).
SELECT
    Category,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY Category
ORDER BY Profit_Margin_Percent DESC;

-- 4.3.5 — High Sales + Low Margin Products
-- Business Question: Which products with > 1,000 in sales generate weak or negative margins?
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY `Product ID`, `Product Name`
HAVING SUM(Sales) > 1000
ORDER BY Profit_Margin_Percent ASC;

-- 4.3.6 — Discount Level vs. Profitability
-- Business Question: How are discount levels associated with sales and profit?
-- Key Finding: 0%–20% discount tiers remain profitable; all tiers >= 30% record net losses.
SELECT
    Discount,
    COUNT(*)                                   AS Transaction_Count,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND(AVG(Profit), 2)                      AS Average_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY Discount
ORDER BY Discount ASC;

-- 4.3.7 — Loss-Making Products
-- Business Question: Which individual products generated negative total profit?
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(SUM(Sales), 2)  AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data
GROUP BY `Product ID`, `Product Name`
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC;

-- 4.3.8 — Sub-Category Profitability Breakdown
-- Highlights loss-making sub-categories (Tables: -17,725.48, Bookcases: -3,472.56, Supplies: -1,189.10)
SELECT
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2)                       AS Total_Sales,
    ROUND(SUM(Profit), 2)                      AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin_Percent
FROM sales_data
GROUP BY Category, `Sub-Category`
ORDER BY Total_Profit ASC;
