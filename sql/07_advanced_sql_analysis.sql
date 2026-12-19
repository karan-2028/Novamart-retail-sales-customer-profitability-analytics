-- ============================================================================
-- Phase 4.7: Advanced SQL Analytics (Window Functions, Pareto, ABC, Time Intelligence)
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- ============================================================================

USE novamart_db;

-- ----------------------------------------------------------------------------
-- 4.7.1 — Customer Revenue Concentration (Pareto) & Value Tier Segmentation
-- Key Findings:
--   - Top 396 of 793 customers contribute ~80% of total revenue (Rank 395: 79.96%, Rank 396: 80.06%).
--   - Customer Value Tiers: High Value (>= 10,000), Medium Value (>= 5,000), Standard Value (< 5,000).
-- ----------------------------------------------------------------------------
WITH customer_sales AS (
    SELECT
        `Customer ID`,
        `Customer Name`,
        Segment,
        SUM(Sales)  AS Total_Sales,
        SUM(Profit) AS Total_Profit
    FROM sales_data
    GROUP BY `Customer ID`, `Customer Name`, Segment
),
ranked_customers AS (
    SELECT
        `Customer ID`,
        `Customer Name`,
        Segment,
        Total_Sales,
        Total_Profit,
        RANK() OVER (ORDER BY Total_Sales DESC) AS Customer_Rank,
        SUM(Total_Sales) OVER (
            ORDER BY Total_Sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS Cumulative_Sales,
        SUM(Total_Sales) OVER () AS Grand_Total_Sales
    FROM customer_sales
)
SELECT
    `Customer ID`,
    `Customer Name`,
    Segment,
    ROUND(Total_Sales, 2)  AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    Customer_Rank,
    ROUND((Cumulative_Sales / Grand_Total_Sales) * 100, 2) AS Cumulative_Revenue_Percent,
    CASE
        WHEN Total_Sales >= 10000 THEN 'High Value'
        WHEN Total_Sales >= 5000  THEN 'Medium Value'
        ELSE 'Standard Value'
    END AS Customer_Value_Tier
FROM ranked_customers
ORDER BY Customer_Rank;

-- ----------------------------------------------------------------------------
-- 4.7.2 — Product ABC Classification (Revenue Contribution Tiers)
-- Rules: Class A <= 80% cumulative revenue | Class B <= 95% | Class C > 95%
-- Verified Boundaries: Rank 422 (79.98%) = A | Rank 423 (80.04%) = B | ~95% at Rank 922–923
-- ----------------------------------------------------------------------------
WITH product_sales AS (
    SELECT
        `Product ID`,
        `Product Name`,
        SUM(Sales) AS Total_Sales
    FROM sales_data
    GROUP BY `Product ID`, `Product Name`
),
ranked_products AS (
    SELECT
        `Product ID`,
        `Product Name`,
        Total_Sales,
        DENSE_RANK() OVER (ORDER BY Total_Sales DESC) AS Product_Rank,
        SUM(Total_Sales) OVER (
            ORDER BY Total_Sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS Cumulative_Sales
    FROM product_sales
),
product_contribution AS (
    SELECT
        *,
        Cumulative_Sales / SUM(Total_Sales) OVER () * 100 AS Cumulative_Revenue_Percent
    FROM ranked_products
)
SELECT
    `Product ID`,
    `Product Name`,
    ROUND(Total_Sales, 2)                                               AS Total_Sales,
    ROUND(Total_Sales / SUM(Total_Sales) OVER () * 100, 2)              AS Revenue_Contribution_Percent,
    Product_Rank,
    ROUND(Cumulative_Revenue_Percent, 2)                                AS Cumulative_Revenue_Percent,
    CASE
        WHEN Cumulative_Revenue_Percent <= 80 THEN 'A'
        WHEN Cumulative_Revenue_Percent <= 95 THEN 'B'
        ELSE 'C'
    END AS Product_Class
FROM product_contribution
ORDER BY Product_Rank;

-- ----------------------------------------------------------------------------
-- 4.7.3 — Year-over-Year (YoY) Sales & Profit Growth
-- Verified YoY Sales Growth: 2015 (-2.83%), 2016 (+29.47%), 2017 (+20.36%)
-- ----------------------------------------------------------------------------
WITH annual_performance AS (
    SELECT
        YEAR(STR_TO_DATE(`Order Date`, '%Y-%m-%d')) AS Sales_Year,
        SUM(Sales)                                  AS Total_Sales,
        SUM(Profit)                                 AS Total_Profit
    FROM sales_data
    GROUP BY Sales_Year
)
SELECT
    Sales_Year,
    ROUND(Total_Sales, 2)  AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(
        (Total_Sales - LAG(Total_Sales) OVER (ORDER BY Sales_Year))
        / NULLIF(LAG(Total_Sales) OVER (ORDER BY Sales_Year), 0) * 100,
        2
    ) AS YoY_Sales_Growth_Percent,
    ROUND(
        (Total_Profit - LAG(Total_Profit) OVER (ORDER BY Sales_Year))
        / NULLIF(LAG(Total_Profit) OVER (ORDER BY Sales_Year), 0) * 100,
        2
    ) AS YoY_Profit_Growth_Percent
FROM annual_performance
ORDER BY Sales_Year;

-- ----------------------------------------------------------------------------
-- 4.7.4 — Rolling 3-Month Sales (Window Frame)
-- Verified Peak: 2017-11 at 228,972.01
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(STR_TO_DATE(`Order Date`, '%Y-%m-%d'), '%Y-%m') AS Sales_Month,
        SUM(Sales)                                                  AS Monthly_Sales
    FROM sales_data
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    ROUND(Monthly_Sales, 2) AS Monthly_Sales,
    ROUND(
        SUM(Monthly_Sales) OVER (
            ORDER BY Sales_Month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS Rolling_3M_Sales
FROM monthly_sales
ORDER BY Sales_Month;

-- ----------------------------------------------------------------------------
-- 4.7.5 — Business Case: High-Sales (>= 5,000) Non-Profitable Products
-- Business Question: Which products generate >= 5,000 in sales yet non-positive profit?
-- ----------------------------------------------------------------------------
SELECT
    `Product ID`,
    `Product Name`,
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2)  AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_data
GROUP BY `Product ID`, `Product Name`, Category, `Sub-Category`
HAVING SUM(Sales) >= 5000 AND SUM(Profit) <= 0
ORDER BY Total_Profit ASC;

-- ----------------------------------------------------------------------------
-- 4.7.6 — Business Case: Best-Performing Category by Region
-- Business Question: Which product category generates the highest profit in each region?
-- Verified Winners: Central (Technology), East (Technology), South (Technology), West (Office Supplies)
-- ----------------------------------------------------------------------------
WITH regional_category AS (
    SELECT
        Region,
        Category,
        ROUND(SUM(Sales), 2)  AS Total_Sales,
        ROUND(SUM(Profit), 2) AS Total_Profit,
        RANK() OVER (
            PARTITION BY Region
            ORDER BY SUM(Profit) DESC
        ) AS Profit_Rank_In_Region
    FROM sales_data
    GROUP BY Region, Category
)
SELECT
    Region,
    Category AS Top_Profit_Category,
    Total_Sales,
    Total_Profit
FROM regional_category
WHERE Profit_Rank_In_Region = 1
ORDER BY Total_Profit DESC;
