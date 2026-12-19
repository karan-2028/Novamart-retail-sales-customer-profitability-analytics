# NovaMart Retail Sales & Customer Profitability Analytics — Complete Project Documentation

Complete technical, analytical, and business documentation for the **NovaMart Retail Sales & Customer Profitability Analytics** project—covering business framing, data grain & 21-column dictionary, data quality validation, SQL methodology & formulas, Aiven cloud database architecture, Google Apps Script JDBC automation, dashboard structure, insights, recommendations, and project limitations.

---

## Table of Contents

1. [Company Background](#1-company-background)
2. [Business Problem & Objectives](#2-business-problem--objectives)
3. [Stakeholders & Core KPI Baseline](#3-stakeholders--core-kpi-baseline)
4. [Retail Domain Context](#4-retail-domain-context)
5. [Dataset Grain & Complete Data Dictionary](#5-dataset-grain--complete-data-dictionary)
6. [Data Quality Assessment](#6-data-quality-assessment)
7. [Analytical Methodology, Segmentation Rules & Caveats](#7-analytical-methodology-segmentation-rules--caveats)
8. [SQL Pipeline & Reporting Views](#8-sql-pipeline--reporting-views)
9. [Cloud Database & Apps Script JDBC Automation](#9-cloud-database--apps-script-jdbc-automation)
10. [Google Sheets Executive Dashboard](#10-google-sheets-executive-dashboard)
11. [Key Analytical Insights](#11-key-analytical-insights)
12. [Business Recommendations](#12-business-recommendations)
13. [Project Limitations](#13-project-limitations)
14. [Summary](#14-summary)

---

## 1. Company Background

**NovaMart Retail Pvt. Ltd.** is a fictional retail case-study framing created around the public Kaggle Superstore retail transaction dataset. NovaMart represents a multi-category retailer selling **Technology**, **Office Supplies**, and **Furniture** products across three customer segments (**Consumer**, **Corporate**, **Home Office**) and four geographical regions (**West**, **East**, **Central**, **South**).

*(Note: NovaMart is an analytical case-study framing; the underlying historical records come from the Kaggle Superstore dataset.)*

---

## 2. Business Problem & Objectives

### Business Problem
NovaMart generates substantial top-line sales (`$2,297,200.86`), yet management lacks visibility into whether revenue is converting into healthy profit—and relies on static flat files rather than automated database-driven reporting. Evaluating revenue alone obscures severe margin leaks where high-revenue categories, regions, SKUs, or even high-spending customers produce weak or negative net profit.

### Project Objectives
Translate management's profitability challenge into 17 measurable analytical questions and an automated cloud-connected reporting pipeline:
1. Establish an accurate executive KPI baseline (sales, profit, unique orders, unique customers, units sold, AOV, profit margin).
2. Compare sales, profit, and margin effectiveness across Categories, Sub-Categories, and Regions.
3. Identify top-performing products alongside high-revenue, loss-making products (`Sales >= $5,000`, `Profit <= $0`).
4. Measure customer revenue concentration (Pareto curve), repeat purchasing behavior, segment performance, and Customer Value Tiers.
5. Evaluate how discount tiers (`0%`–`80%`) associate with net profitability.
6. Analyze multi-year, quarterly, and 48-month performance trajectories.
7. Automate reporting from a hosted cloud MySQL database into a live executive Google Sheets dashboard.

---

## 3. Stakeholders & Core KPI Baseline

- **Executive / Management Stakeholders:** Monitor overall profitability health, multi-year growth trajectory, and strategic priorities.
- **Category & Merchandising Managers:** Inspect SKU-level profitability, ABC revenue classification, and discount-vs-margin performance.
- **Regional & Sales Operations Leads:** Evaluate regional margin gaps and retention across high-value customer tiers.

| KPI Metric | SQL Definition | Verified Value |
| --- | --- | ---: |
| **Total Sales** | `ROUND(SUM(Sales), 2)` | `$2,297,200.86` |
| **Total Profit** | `ROUND(SUM(Profit), 2)` | `$286,397.02` |
| **Total Orders** | `COUNT(DISTINCT \`Order ID\`)` | `5,009` |
| **Total Customers** | `COUNT(DISTINCT \`Customer ID\`)` | `793` |
| **Total Quantity** | `SUM(Quantity)` | `37,873` |
| **Average Order Value (AOV)** | `ROUND(SUM(Sales) / COUNT(DISTINCT \`Order ID\`), 2)` | `$458.61` |
| **Overall Profit Margin (%)** | `ROUND((SUM(Profit) / SUM(Sales)) * 100, 2)` | `12.47%` |
| **Avg. Revenue per Customer** | `ROUND(SUM(Sales) / COUNT(DISTINCT \`Customer ID\`), 2)` | `$2,896.85` |

---

## 4. Retail Domain Context

In multi-category retail, **gross revenue and unit volume do not equal bottom-line profit**. Big-ticket categories such as Furniture or heavy hardware carry distinct cost structures, fulfillment sensitivity, and discounting exposure compared to repeatable office consumables or copiers. Tracking **Profit Margin %** alongside revenue at category, sub-category, region, and SKU levels prevents scaling unprofitable sales volume.

---

## 5. Dataset Grain & Complete Data Dictionary

### 5.1 Dataset Grain & Key Identifiers

- **Source File:** [`../data/raw/sales_data.csv`](../data/raw/sales_data.csv) (`9,994` rows × `21` columns, `2014-01-02` to `2017-12-30`, `48` months, `16` quarters).
- **Table Grain:** **Order-line level**—each row represents a single product line item within a customer order.
  - **`Row ID`** (`1`–`9,994`) uniquely identifies every row and serves as the `PRIMARY KEY` (required for Aiven Cloud MySQL `sql_require_primary_key`).
  - **`Order ID`** (`5,009` distinct values) repeats whenever an order contains multiple line items; always count orders with `COUNT(DISTINCT \`Order ID\`)`.
  - **`Customer ID`** (`793` distinct values) repeats across orders and lines; always count customers with `COUNT(DISTINCT \`Customer ID\`)`.
  - **`Product ID`** (`1,862` distinct IDs vs. `1,850` distinct `Product Name`s and `1,894` distinct `(Product ID, Product Name, Category, Sub-Category)` combinations): `32` `Product ID` values map to more than one `Product Name`. Grouping product reporting by `` `Product ID`, `Product Name`, Category, `Sub-Category` `` prevents silently merging distinct product names.

### 5.2 Column-by-Column Reference (21 Columns)

| # | Column Name | MySQL Type | Example Value | Nullable | Business Definition |
| ---: | --- | --- | --- | --- | --- |
| 1 | `Row ID` | `INT` (PK) | `1` | No | Unique sequential row identifier (`1`–`9,994`) |
| 2 | `Order ID` | `VARCHAR(30)` | `CA-2016-152156` | No | Unique customer order identifier |
| 3 | `Order Date` | `VARCHAR(20)` | `2016-08-11` | No | Order date string (`YYYY-MM-DD`); parsed via `STR_TO_DATE(\`Order Date\`, '%Y-%m-%d')` |
| 4 | `Ship Date` | `VARCHAR(20)` | `2016-11-11` | No | Shipment date string (`YYYY-MM-DD`) |
| 5 | `Ship Mode` | `VARCHAR(30)` | `Second Class` | No | Delivery tier (`Standard Class`, `Second Class`, `First Class`, `Same Day`) |
| 6 | `Customer ID` | `VARCHAR(20)` | `CG-12520` | No | Unique customer identifier |
| 7 | `Customer Name` | `VARCHAR(100)` | `Claire Gute` | No | Customer display name |
| 8 | `Segment` | `VARCHAR(30)` | `Consumer` | No | Market segment (`Consumer`, `Corporate`, `Home Office`) |
| 9 | `Country` | `VARCHAR(50)` | `United States` | No | Country (`United States` for all rows) |
| 10 | `City` | `VARCHAR(100)` | `Henderson` | No | Customer city |
| 11 | `State` | `VARCHAR(100)` | `Kentucky` | No | Customer state |
| 12 | `Postal Code` | `INT` | `42420` | Yes | Numeric postal/ZIP code |
| 13 | `Region` | `VARCHAR(30)` | `South` | No | Geographical sales region (`West`, `East`, `Central`, `South`) |
| 14 | `Product ID` | `VARCHAR(30)` | `FUR-BO-10001798` | No | Product identifier |
| 15 | `Category` | `VARCHAR(50)` | `Furniture` | No | Top-level product category (`Technology`, `Office Supplies`, `Furniture`) |
| 16 | `Sub-Category` | `VARCHAR(50)` | `Bookcases` | No | Product sub-category (`17` unique sub-categories) |
| 17 | `Product Name` | `VARCHAR(255)` | `Bush Somerset Collection Bookcase` | No | Product title/description |
| 18 | `Sales` | `DOUBLE` | `261.96` | No | Line-item revenue (USD) |
| 19 | `Quantity` | `INT` | `2` | No | Units sold on the order line |
| 20 | `Discount` | `DOUBLE` | `0.2` | No | Discount fraction applied (`0.00` to `0.80`) |
| 21 | `Profit` | `DOUBLE` | `41.9136` | No | Net line-item profit or loss (USD) |

### 5.3 Derived Fields Used in SQL Views & Analysis

| Derived Field | Definition / Formula | Used In |
| --- | --- | --- |
| `AOV` | `ROUND(SUM(Sales) / COUNT(DISTINCT \`Order ID\`), 2)` | `vw_kpi_summary` |
| `Profit_Margin_Percent` | `(SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100` (rounded to 2 decimals in summary views) | All reporting views |
| `Sales_Month` | `DATE_FORMAT(STR_TO_DATE(\`Order Date\`, '%Y-%m-%d'), '%Y-%m')` | `vw_monthly_performance`, time-series SQL |
| `Sales_Rank` / `Profit_Rank` | `ROW_NUMBER() OVER (ORDER BY SUM(Sales) DESC, <ID>)` | `vw_product_performance`, `vw_customer_performance` |
| `Customer_Value_Tier` | `High Value` (`>= 10,000`), `Medium Value` (`5,000–9,999.99`), `Standard Value` (`< 5,000`) | `vw_customer_performance` |
| `Product_Class` (ABC) | `A` (`Cum% <= 80%`), `B` (`80% < Cum% <= 95%`), `C` (`> 95%`) | `sql/07_advanced_sql_analysis.sql` |

---

## 6. Data Quality Assessment

Validated via [`../sql/02_data_quality_checks.sql`](../sql/02_data_quality_checks.sql):
- **Ingestion Integrity:** `9,994` rows loaded via MySQL CLI `LOAD DATA LOCAL INFILE` with `0` warnings.
- **Completeness:** `0` missing/`NULL` or empty values across all `21` columns.
- **Uniqueness:** `9,994` unique `Row ID`s; `0` duplicate complete rows.
- **Grain Accuracy:** Multi-item orders handled via `COUNT(DISTINCT \`Order ID\`)` (`5,009`) and `COUNT(DISTINCT \`Customer ID\`)` (`793`).
- **Date Parsing:** Text dates (`YYYY-MM-DD`) validated against `STR_TO_DATE(..., '%Y-%m-%d')` with `0` parse failures across `48` months (`2014-01` to `2017-12`).

---

## 7. Analytical Methodology, Segmentation Rules & Caveats

### 7.1 Segmentation & Classification Rules
- **Customer Value Tiers (`vw_customer_performance`):**
  - `High Value`: Total Customer Sales `>= $10,000` (`20` customers; `$264,909.67` sales; `$55,536.02` profit)
  - `Medium Value`: `$5,000 <= Total Customer Sales < $10,000` (`97` customers; `$647,048.60` sales; `$84,777.06` profit)
  - `Standard Value`: Total Customer Sales `< $5,000` (`676` customers; `$1,385,242.59` sales; `$146,083.94` profit)
- **Product ABC Classification (`sql/07_advanced_sql_analysis.sql`):**
  - Ranked descending by total sales via `DENSE_RANK()`, with cumulative revenue computed using `SUM() OVER (ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)`:
    - **Class A (`<= 80%`):** Ranks `1–422` (Rank `422` reaches `79.98%`)
    - **Class B (`> 80% to <= 95%`):** Ranks `423–923` (Rank `923` reaches `95.00%`)
    - **Class C (`> 95%`):** Ranks `924–1,894`
- **High-Sales, Negative-Profit Filter:** `SUM(Sales) >= 5,000` and `SUM(Profit) <= 0` (`25` SKUs flagged).

### 7.2 Methodological Caveats & Engineering Notes
1. **Precision Handling:** Reusable product and customer views retain full floating-point precision from `SUM()` so downstream pivots and ratio calculations do not compound rounding errors; executive KPIs are rounded to 2 decimals.
2. **Date Ingestion Consistency:** `Order Date` and `Ship Date` in `data/raw/sales_data.csv` follow `YYYY-MM-DD` strings exported from the staging workbook prior to MySQL CLI ingestion. During that spreadsheet export, regional date parsing transposed day and month on ambiguous `DD <= 12` entries relative to the raw US `MM/DD/YYYY` Kaggle CSV. Annual, category, regional, product, customer, and discount totals are unaffected; all time-series SQL queries, reporting views, and dashboard monthly/quarterly charts strictly match the ingested `novamart_db.sales_data` table.
3. **Observational vs. Causal Claims:** Negative profit across discount tiers `>= 30%` demonstrates a strong observational association rather than single-factor causal proof, as SKU unit cost, freight, and returns are not broken out separately.
4. **Deterministic View Ranking (`ROW_NUMBER()` vs. `RANK()`):** Product sales contain rounded value ties across `1,894` product combinations (`1,851` distinct rounded sales values). Reporting views (`vw_product_performance`, `vw_customer_performance`) use `ROW_NUMBER()` with a deterministic ID tie-breaker (`Product ID` / `Customer ID`) so downstream batch validation in `apps-script/code.gs` always receives sequential ranks `1..N`.

---

## 8. SQL Pipeline & Reporting Views

The project uses a pure SQL + cloud database + spreadsheet automation stack (no Python, Power BI, or machine learning), organized into eight scripts inside [`../sql/`](../sql/):

| Script | Coverage |
| --- | --- |
| [`01_database_setup.sql`](../sql/01_database_setup.sql) | `novamart_db.sales_data` schema (`Row ID` PK) & MySQL CLI `LOAD DATA LOCAL INFILE` |
| [`02_data_quality_checks.sql`](../sql/02_data_quality_checks.sql) | Row counts, null audit, duplicate check, grain check, date & domain sanity checks |
| [`03_kpi_and_sales_analysis.sql`](../sql/03_kpi_and_sales_analysis.sql) | Executive KPI baseline + sales breakdowns by Category, Sub-Category, Region, State, Segment |
| [`04_profitability_and_discount_analysis.sql`](../sql/04_profitability_and_discount_analysis.sql) | Category/Regional margins, sub-category drag, `0%–80%` discount tiers, loss-making SKUs |
| [`05_customer_and_product_analysis.sql`](../sql/05_customer_and_product_analysis.sql) | Top customers, repeat vs. one-time buyers (`781` vs. `12`), product matrix, window rankings |
| [`06_time_series_analysis.sql`](../sql/06_time_series_analysis.sql) | Annual, quarterly, calendar-month trends, MoM `LAG()` growth, running cumulative totals |
| [`07_advanced_sql_analysis.sql`](../sql/07_advanced_sql_analysis.sql) | Customer 80% Pareto & tiers, Product ABC tiers, YoY growth, rolling 3M window, regional winners |
| [`08_reporting_views.sql`](../sql/08_reporting_views.sql) | 6 reusable views (`vw_kpi_summary` … `vw_customer_performance`) powering Apps Script |

---

## 9. Cloud Database & Apps Script JDBC Automation

```text
Kaggle CSV -> Local MySQL 8.0.46 (novamart_db.sales_data) -> SQL Analysis & 6 Reporting Views
   -> Aiven Cloud MySQL 8.4.8 (SSL + Primary Key)
   -> Google Apps Script JDBC (PropertiesService + JSON_ARRAYAGG)
   -> Google Sheets (7 Tabs) -> Executive Dashboard -> Business Insights & Recommendations
```

- **Cloud Hosting:** Migrated `novamart_db.sales_data` and all six reporting views to **Aiven Cloud MySQL 8.4.8** (`mysql-745`, SSL required, `Row ID` Primary Key).
- **Credential Separation:** [`../apps-script/code.gs`](../apps-script/code.gs) reads `AIVEN_HOST`, `AIVEN_PORT`, `AIVEN_DATABASE`, `AIVEN_USERNAME`, and `AIVEN_PASSWORD` from `PropertiesService.getScriptProperties()`.
- **Batch Performance Optimization (`JSON_ARRAYAGG`):** Product (`1,894` rows) and customer (`793` rows) views are serialized into single JSON payloads in MySQL (`~1.6–2.0s` SQL, `~0.04–0.06s` JDBC fetch), parsed and sorted explicitly by `Sales_Rank` in JavaScript, and written via single `setValues()` calls.
- **Helper-Safe Refresh:** `refreshAllReports()` clears only automated output columns (`A:G`, `A:L`, `A:K`) so Pivot Tables and helper tables (`I+`, `N+`, `M+`) stay intact. See [`../apps-script/README.md`](../apps-script/README.md) for setup details.

---

## 10. Google Sheets Executive Dashboard

The **NovaMart Retail Analytics Dashboard** in Google Sheets presents **7 KPI cards** and **12 charts** across three analytical sections (*Sales & Profit Trends*, *Category & Regional Performance*, and *Customer & Product Performance*). See [`../dashboard/README.md`](../dashboard/README.md) for screenshots, tab mapping, and the live viewer link.

---

## 11. Key Analytical Insights

1. **Overall Profitability:** NovaMart generated `$2,297,200.86` in sales and `$286,397.02` in profit (`12.47%` margin; `$458.61` AOV).
2. **Technology Leads Performance:** Technology generated `$836,154.03` in sales and `$145,454.95` in profit (`17.40%` margin), followed closely in margin by Office Supplies (`17.04%`, `$122,490.80` profit).
3. **Furniture Margin Collapse:** Despite `$741,999.80` in sales (higher than Office Supplies), Furniture generated only `$18,451.27` in profit (`2.49%` margin). At the sub-category level, **Tables** (`$206,965.53` sales, `-$17,725.48` profit) and **Bookcases** (`$114,880.00` sales, `-$3,472.56` profit) drove severe losses.
4. **West Leads Regions; Central Lags:** West achieved `$725,457.82` sales and `$108,418.45` profit (`14.94%` margin). Central generated `$501,239.89` in sales (more than South's `$391,721.91`) yet produced less profit (`$39,706.36`, `7.92%` margin vs. South's `11.93%`).
5. **High-Sales Loss-Making SKUs:** `25` products with `>= $5,000` in sales recorded net losses—including `Cubify CubeX 3D Printer Double Head Print` (`$11,099.96` sales, `-$8,879.97`), `Lexmark MX611dhe` (`$16,829.90` sales, `-$4,589.97`), `GBC DocuBind P400` (`$17,965.07` sales, `-$1,878.17`), and `Cisco TelePresence System EX90` (`$22,638.48` sales, `-$1,811.08`). Meanwhile, `Canon imageCLASS 2200 Advanced Copier` led both sales (`$61,599.82`) and profit (`$25,199.93`).
6. **Broad Customer Concentration (Not 80/20):** Reaching ~80% of total revenue required **396 of 793 customers** (`49.9%` of customers; Rank 395 `79.96%`, Rank 396 `80.06%`).
7. **High Repeat Engagement & Sales-vs-Profit Divergence:** `781` of `793` customers (`98.49%`) placed more than one order (`12` one-time customers, `1.51%`). Top-revenue customer `Sean Miller` (`$25,043.05` sales) had negative aggregate profit (`-$1,980.74`), whereas `Tamara Chand` led total profit (`$8,981.32`).
8. **Customer Segments & Value Tiers:** Consumer generated `$1,161,401.34` sales (`$134,119.21` profit, `409` customers), Corporate `$706,146.37` (`$91,979.13`, `236` customers), and Home Office `$429,653.15` (`$60,298.68`, `148` customers). Standard Value (`676` customers) drove `$1,385,242.59` sales; Medium Value (`97`) `$647,048.60`; High Value (`20`) `$264,909.67` (`20.96%` margin).
9. **Discounts Above 20% Correlate With Net Losses:** Discount tiers `0%`–`20%` (`0%`: `+$320,987.60`, `20%`: `+$90,337.31`) were net profitable, whereas every tier from `30%` through `80%` recorded negative aggregate profit (`70%`: `-$40,075.36`, `80%`: `-$30,539.04`, `40%`: `-$23,057.05`, `50%`: `-$20,506.43`, `30%`: `-$10,369.28`).
10. **Strong Post-2015 Trajectory:** Sales dipped `-2.83%` in `2015` (`$470,532.51` vs. `$484,247.50` in `2014`) before surging `+29.47%` in `2016` (`$609,205.60`) and `+20.36%` in `2017` (`$733,215.26`). Profit grew every consecutive year (`$49.5K` → `$61.6K` → `$81.8K` → `$93.4K`). Peak rolling 3-month sales occurred in `2017-11` (`$228,972.01`).

---

## 12. Business Recommendations

| # | Recommendation | Evidence-Based Rationale |
| ---: | --- | --- |
| 1 | **Audit the 25 high-sales, negative-profit SKUs** | Products generating `>= $5,000` in revenue yet net losses (e.g., `Cubify CubeX`, `Lexmark MX611dhe`, `Cisco EX90`) actively drain earnings as volume grows. |
| 2 | **Investigate Furniture—especially Tables & Bookcases** | Furniture yields only `2.49%` margin despite `$742K` in revenue; `Tables` alone lost `$17,725.48`. Review pricing, vendor costs, and discounting on these lines. |
| 3 | **Review promotional discounting above 20%** | Every discount tier `>= 30%` recorded aggregate losses (`-$10.4K` to `-$40.1K`), whereas `0%–20%` remained net profitable. |
| 4 | **Conduct an operational margin review in Central Region** | Central generates `$109.5K` more sales than South (`$501.2K` vs. `$391.7K`) yet earns less profit (`$39.7K` vs. `$46.7K`, `7.92%` margin). |
| 5 | **Protect and nurture the broad ~396-customer core + High/Medium tiers** | Because 80% of revenue spans ~50% of customers rather than a tiny 20% slice, retention programs should target broad repeat engagement across High/Medium value tiers (`117` customers generating `$912K`). |
| 6 | **Separate revenue leaders from true profit leaders in KPI scorecards** | Evaluate merchandising teams on both Sales and Profit Margin % (exemplified by `Canon imageCLASS 2200` and `Copiers` at `37.20%` margin) rather than top-line revenue alone. |

---

## 13. Project Limitations

1. **Historical Scope:** Covers `2014–2017` transactions only; not real-time operational data.
2. **Descriptive, Not Predictive:** Does not include forecasting or machine-learning models.
3. **No Causality Claims:** Observational SQL analysis identifies strong associations (e.g., high discounts and losses) without isolating causal root causes.
4. **Incomplete Cost Granularity:** Cost of goods sold, freight/shipping fees, returns, and marketing overhead are not broken out separately from `Profit`.
5. **No External Context:** Competitor pricing, macroeconomic shifts, and vendor terms are outside the dataset.
6. **Portfolio Scale:** Built on MySQL, Aiven Cloud MySQL, Apps Script JDBC, and Google Sheets rather than an enterprise warehouse/orchestrator.

---

## 14. Summary

NovaMart demonstrates a complete, reproducible business analytics workflow: raw transaction ingestion and data quality auditing in MySQL, business-question-driven SQL and window-function analysis, centralized SQL reporting views hosted on Aiven Cloud MySQL, automated JDBC-to-Sheets data synchronization via Google Apps Script, and an executive dashboard translated into evidence-based management recommendations.
