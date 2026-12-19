# Data Directory

## Dataset Overview

- **File:** [`raw/sales_data.csv`](raw/sales_data.csv)
- **Source:** Kaggle Superstore Sales Dataset (framed around fictional retail case study **NovaMart Retail Pvt. Ltd.**)
- **Granularity (Grain):** Order-line level (one row per product line item within an order)
- **Record Count:** 9,994 rows × 21 columns
- **Historical Period:** 2014–2017 (48 months, 16 quarters)
- **Unique Orders:** 5,009 (`COUNT(DISTINCT Order ID)`)
- **Unique Customers:** 793 (`COUNT(DISTINCT Customer ID)`)
- **Unique Product IDs / Product Combinations:** 1,862 distinct `Product ID` values / 1,894 distinct `(Product ID, Product Name, Category, Sub-Category)` combinations

## Data Quality Summary

| Check | Result | Notes |
| --- | --- | --- |
| Total rows | 9,994 | Confirmed via MySQL CLI `LOAD DATA LOCAL INFILE` (`0` warnings) |
| Unique `Row ID`s | 9,994 | Used as Primary Key (`sql_require_primary_key` on Aiven MySQL) |
| Missing values (`NULL` / empty) | 0 | Verified across all 21 columns |
| Complete duplicate rows | 0 | Verified at full-row and `Row ID` levels |
| `Order Date` & `Ship Date` format | `YYYY-MM-DD` (text on raw load) | Converted via `STR_TO_DATE(..., '%Y-%m-%d')` in SQL queries and views |

> **Date Formatting Note:** The source dataset committed in `raw/sales_data.csv` matches the exact UTF-8 CSV ingested into local MySQL (`novamart_db`) and Aiven Cloud MySQL (`NovaMart - Superstore - Dataset.csv`). During Google Sheets export prior to MySQL ingestion, date strings were standardized to `YYYY-MM-DD` with regional date parsing on ambiguous `DD <= 12` dates compared to the raw US `MM/DD/YYYY` Kaggle export. All SQL scripts, reporting views, dashboard figures, and executive report totals align strictly with this ingested `sales_data` table for full reproducibility.

## Data Dictionary (21 Columns)

| Column | SQL Type (Ingest) | Description |
| --- | --- | --- |
| `Row ID` | `INT` (`PRIMARY KEY`) | Unique row identifier (`1` to `9,994`) |
| `Order ID` | `VARCHAR(30)` | Order identifier (multiple rows can share one `Order ID`) |
| `Order Date` | `VARCHAR(20)` | Order placement date (`YYYY-MM-DD`) |
| `Ship Date` | `VARCHAR(20)` | Order shipment date (`YYYY-MM-DD`) |
| `Ship Mode` | `VARCHAR(30)` | Shipping tier (`Standard Class`, `Second Class`, `First Class`, `Same Day`) |
| `Customer ID` | `VARCHAR(20)` | Unique customer identifier |
| `Customer Name` | `VARCHAR(100)` | Customer full name |
| `Segment` | `VARCHAR(30)` | Customer segment (`Consumer`, `Corporate`, `Home Office`) |
| `Country` | `VARCHAR(50)` | Country (`United States`) |
| `City` | `VARCHAR(100)` | Customer city |
| `State` | `VARCHAR(100)` | Customer state |
| `Postal Code` | `INT` | Postal / ZIP code |
| `Region` | `VARCHAR(30)` | Sales region (`West`, `East`, `Central`, `South`) |
| `Product ID` | `VARCHAR(30)` | Product catalog identifier |
| `Category` | `VARCHAR(50)` | Product category (`Technology`, `Office Supplies`, `Furniture`) |
| `Sub-Category` | `VARCHAR(50)` | Product sub-category (17 sub-categories) |
| `Product Name` | `VARCHAR(255)` | Product display name |
| `Sales` | `DOUBLE` | Line-item revenue (USD) |
| `Quantity` | `INT` | Units sold on the order line |
| `Discount` | `DOUBLE` | Fractional discount applied (`0.00` to `0.80`, i.e., `0%`–`80%`) |
| `Profit` | `DOUBLE` | Line-item profit or loss (USD) |

> See [../docs/project_documentation.md](../docs/project_documentation.md#5-dataset-grain--complete-data-dictionary) for extended grain nuances and business metric formulas.
