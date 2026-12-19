-- ============================================================================
-- Phase 4.6: Time-Series Performance Analysis
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- Note: Parses YYYY-MM-DD text dates stored in novamart_db.sales_data
-- ============================================================================

USE novamart_db;

-- 4.6.1 — Annual Sales Trend
-- Business Question: How did annual sales change over 2014–2017?
SELECT
    YEAR(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Sales_Year,
    ROUND(SUM(Sales), 2)                        AS Total_Sales
FROM sales_data
GROUP BY Sales_Year
ORDER BY Sales_Year;

-- 4.6.2 — Annual Profit Trend
-- Business Question: How has annual profit changed over 2014–2017?
SELECT
    YEAR(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Sales_Year,
    ROUND(SUM(Profit), 2)                       AS Total_Profit
FROM sales_data
GROUP BY Sales_Year
ORDER BY Sales_Year;

-- 4.6.3 — Aggregated Calendar Month Sales (Across All Years)
-- Business Question: Which calendar months generate the highest cumulative revenue?
-- Verified Peak: November (271,693.75)
SELECT
    MONTH(STR_TO_DATE(`Order Date`, '%Y-%m-%d'))     AS Month_No,
    MONTHNAME(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Month_Name,
    ROUND(SUM(Sales), 2)                             AS Total_Sales
FROM sales_data
GROUP BY Month_No, Month_Name
ORDER BY Month_No;

-- 4.6.4 — Aggregated Calendar Month Profit (Across All Years)
-- Business Question: Which calendar months generate the highest cumulative profit?
-- Verified Peak: September (34,554.88)
SELECT
    MONTH(STR_TO_DATE(`Order Date`, '%Y-%m-%d'))     AS Month_No,
    MONTHNAME(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Month_Name,
    ROUND(SUM(Profit), 2)                            AS Total_Profit
FROM sales_data
GROUP BY Month_No, Month_Name
ORDER BY Month_No;

-- 4.6.5 — Quarterly Sales Distribution
-- Business Question: Which quarter contributes the highest cumulative revenue?
-- Verified Peak: Q4 (704,815.41)
SELECT
    QUARTER(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Quarter_No,
    ROUND(SUM(Sales), 2)                           AS Total_Sales
FROM sales_data
GROUP BY Quarter_No
ORDER BY Quarter_No;

-- 4.6.6 — Month-over-Month (MoM) Sales Change Across All 48 Months
-- Business Question: How much did sales grow or decline compared with the prior month?
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m') AS Sales_Month,
        SUM(Sales)                                                  AS Total_Sales
    FROM sales_data
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Sales - LAG(Total_Sales) OVER (ORDER BY Sales_Month), 2) AS Sales_Change,
    ROUND(
        (Total_Sales - LAG(Total_Sales) OVER (ORDER BY Sales_Month))
        / NULLIF(LAG(Total_Sales) OVER (ORDER BY Sales_Month), 0) * 100,
        2
    ) AS MoM_Growth_Percent
FROM monthly_sales
ORDER BY Sales_Month;

-- 4.6.7 — Running Cumulative Sales Over Time
-- Business Question: How does cumulative revenue accumulate across all 48 months?
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m') AS Sales_Month,
        SUM(Sales)                                                  AS Total_Sales
    FROM sales_data
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    ROUND(Total_Sales, 2)                                      AS Monthly_Sales,
    ROUND(SUM(Total_Sales) OVER (ORDER BY Sales_Month), 2)     AS Running_Total_Sales
FROM monthly_sales
ORDER BY Sales_Month;
