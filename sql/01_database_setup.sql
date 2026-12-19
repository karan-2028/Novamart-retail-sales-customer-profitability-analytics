-- ============================================================================
-- Phase 1 & 2: Database Setup and Data Ingestion
-- Project: NovaMart Retail Sales & Customer Profitability Analytics
-- Target DBMS: MySQL 8.0+ (Local) / MySQL 8.4+ (Aiven Cloud)
-- ============================================================================

-- 1. Create and select the project database
CREATE DATABASE IF NOT EXISTS novamart_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE novamart_db;

-- 2. Create the main order-line transaction table
-- Note: `Row ID` is defined as PRIMARY KEY to satisfy Aiven's
-- `sql_require_primary_key` setting during cloud migration.
DROP TABLE IF EXISTS sales_data;

CREATE TABLE sales_data (
    `Row ID`        INT           NOT NULL,
    `Order ID`      VARCHAR(30)   NOT NULL,
    `Order Date`    VARCHAR(20)   NOT NULL,
    `Ship Date`     VARCHAR(20)   NOT NULL,
    `Ship Mode`     VARCHAR(30)   NOT NULL,
    `Customer ID`   VARCHAR(20)   NOT NULL,
    `Customer Name` VARCHAR(100)  NOT NULL,
    `Segment`       VARCHAR(30)   NOT NULL,
    `Country`       VARCHAR(50)   NOT NULL,
    `City`          VARCHAR(100)  NOT NULL,
    `State`         VARCHAR(100)  NOT NULL,
    `Postal Code`   INT           DEFAULT NULL,
    `Region`        VARCHAR(30)   NOT NULL,
    `Product ID`    VARCHAR(30)   NOT NULL,
    `Category`      VARCHAR(50)   NOT NULL,
    `Sub-Category`  VARCHAR(50)   NOT NULL,
    `Product Name`  VARCHAR(255)  NOT NULL,
    `Sales`         DOUBLE        NOT NULL,
    `Quantity`      INT           NOT NULL,
    `Discount`      DOUBLE        NOT NULL,
    `Profit`        DOUBLE        NOT NULL,
    PRIMARY KEY (`Row ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Bulk CSV ingestion via MySQL Command Line Client
-- Run from MySQL CLI (requires local_infile enabled on server and client):
--   SET GLOBAL local_infile = 1;
--
-- Replace <PROJECT_ROOT> with your local repository path before executing:
/*
LOAD DATA LOCAL INFILE '<PROJECT_ROOT>/data/raw/sales_data.csv'
INTO TABLE sales_data
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;
*/

-- 4. Post-ingestion verification
SELECT
    COUNT(*)                AS Total_Rows_Loaded,
    COUNT(DISTINCT `Row ID`) AS Unique_Row_IDs,
    MIN(`Row ID`)           AS Min_Row_ID,
    MAX(`Row ID`)           AS Max_Row_ID
FROM sales_data;
