# NovaMart Retail Sales & Customer Profitability Analytics

**End-to-end retail analytics and cloud reporting automation pipeline** built with **MySQL 8**, **SQL**, **Aiven Cloud MySQL**, **Google Apps Script (JDBC)**, and **Google Sheets**—translating 9,994 retail order-line transactions into executive KPIs, profitability diagnostics, and automated dashboard reporting.

[![MySQL](https://img.shields.io/badge/MySQL-8.0%20%7C%208.4-4479A1?style=flat&logo=mysql&logoColor=white)](#tech-stack)
[![Aiven](https://img.shields.io/badge/Cloud%20DB-Aiven%20MySQL-FF355E?style=flat)](#architecture)
[![Google Apps Script](https://img.shields.io/badge/Automation-Google%20Apps%20Script%20(JDBC)-4285F4?style=flat&logo=google&logoColor=white)](#automation--performance-optimization)
[![Google Sheets](https://img.shields.io/badge/Dashboard-Google%20Sheets-34A853?style=flat&logo=googlesheets&logoColor=white)](#dashboard-preview)

> **Live Interactive Dashboard (View Only):** [Open NovaMart Retail Analytics Dashboard](https://docs.google.com/spreadsheets/d/1mCjYWT5U9cLYybySwWEEmlK81IWwFlz3N1TY3ZKhcxM/edit?usp=sharing) · **Executive Brief (3-page PDF):** [`reports/NovaMart_Executive_Brief.pdf`](reports/NovaMart_Executive_Brief.pdf) · **Full Project Report (11-page PDF):** [`reports/NovaMart_Final_Project_Report.pdf`](reports/NovaMart_Final_Project_Report.pdf)

---

## Business Problem

NovaMart Retail Pvt. Ltd. *(fictional retail case study framed on the Kaggle Superstore dataset, 2014–2017)* generates strong top-line revenue (`$2.30M`), yet management lacks clarity on whether sales convert into healthy profit across categories, regions, customers, products, and promotional discounts.

**Core Objective:** Identify where profit is generated, pinpoint revenue-heavy loss pockets, measure customer concentration, and automate cloud-to-dashboard reporting without relying on manual CSV refreshes.

---

## Key KPIs at a Glance

| Total Sales | Total Profit | Total Orders | Total Customers | Units Sold | Avg Order Value | Profit Margin |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **$2,297,200.86** | **$286,397.02** | **5,009** | **793** | **37,873** | **$458.61** | **12.47%** |

---

## Dashboard Preview

### Executive KPIs & Sales / Profit Trends
![Dashboard Overview and Trends](dashboard/screenshots/01_dashboard_overview_and_trends.png)

### Category & Regional Performance
![Category and Regional Performance](dashboard/screenshots/02_category_and_regional_performance.png)

> See all 4 dashboard views and tab architecture in [`dashboard/README.md`](dashboard/README.md).

---

## Tech Stack

| Layer | Technology | Role in Project |
| --- | --- | --- |
| **Source Data** | Kaggle Superstore CSV (`9,994 × 21`) | Raw order-line retail transactions (`2014–2017`) |
| **Local Database** | MySQL Server `8.0.46`, MySQL Workbench & CLI | Schema design, `LOAD DATA LOCAL INFILE`, data quality checks |
| **Analytics & Views** | SQL (CTEs, Window Functions, Views) | Business analysis, Pareto/ABC ranking, 6 reusable views (`vw_*`) |
| **Cloud Hosting** | Aiven Cloud MySQL `8.4.8` | SSL-secured hosted reporting database (`novamart_db`) |
| **Automation** | Google Apps Script (JavaScript + JDBC) | Cloud-to-Sheets refresh via `PropertiesService` & `JSON_ARRAYAGG` |
| **Presentation** | Google Sheets | 7 reporting/dashboard tabs, 7 KPI cards, 12 executive charts |

*(Note: This project was intentionally engineered using SQL, MySQL, Aiven, Google Apps Script, and Google Sheets—without Python, Power BI, or machine learning.)*

---

## Architecture

```mermaid
flowchart LR
    A["Kaggle CSV (9,994 rows)"] --> B["Local MySQL 8.0.46 (novamart_db.sales_data)"]
    B --> C["SQL Business & Advanced Analysis (01–07)"]
    C --> D["6 SQL Reporting Views (08_reporting_views.sql)"]
    D --> E["Aiven Cloud MySQL 8.4.8 (SSL + Primary Key)"]
    E --> F["Google Apps Script JDBC (JSON_ARRAYAGG + PropertiesService)"]
    F --> G["Google Sheets Dashboard (7 Tabs, 7 KPIs, 12 Charts)"]
```

---

## Key Analytical Findings

1. **Category Margin Divergence:** **Technology** (`$836,154.03` sales, `17.40%` margin) and **Office Supplies** (`$719,047.03` sales, `17.04%` margin) drive profitability, while **Furniture** (`$741,999.80` sales) earns only a **`2.49%` margin** (`$18,451.27` profit)—pulled down heavily by **Tables** (`-$17,725.48` profit) and **Bookcases** (`-$3,472.56`).
2. **Regional Imbalance:** **West** leads on both revenue and margin (`$725,457.82` sales, `14.94%` margin). **Central** generates `$501,239.89` in sales—more than **South** (`$391,721.91`)—yet produces lower profit (`$39,706.36`, **`7.92%` margin** vs. South's `11.93%`).
3. **High-Revenue Loss-Making Products:** `25` products with `>= $5,000` in sales produced net losses—including *Cubify CubeX 3D Printer Double Head Print* (`$11,099.96` sales, `-$8,879.97`), *Lexmark MX611dhe* (`-$4,589.97`), *GBC DocuBind P400* (`-$1,878.17`), and *Cisco TelePresence System EX90* (`-$1,811.08`). Meanwhile, *Canon imageCLASS 2200 Advanced Copier* ranked #1 in both sales (`$61,599.82`) and profit (`$25,199.93`).
4. **Discount Threshold Pattern:** Orders with `0%–20%` discounts remained net profitable (`0%`: `$320,987.60`; `20%`: `$90,337.31`), whereas **every discount tier `>= 30%` recorded negative aggregate profit** (e.g., `70%`: `-$40,075.36`; `80%`: `-$30,539.04`).
5. **Customer Concentration & Retention:** Reaching ~80% of revenue required **396 of 793 customers** (`49.9%` of the base, not a 20% Pareto concentration), while **98.49%** (`781` customers) were repeat buyers.
6. **Multi-Year Growth Trajectory:** After a slight `-2.83%` sales dip in `2015`, revenue expanded `+29.47%` in `2016` and `+20.36%` in `2017` (`$733,215.26`), with total annual profit rising consecutively every year (`$49.5K` → `$93.4K`).

---

## Business Recommendations

1. **Audit the 25 high-sales, loss-making SKUs** to re-evaluate pricing, discounting, and vendor margins.
2. **Conduct a Furniture sub-category review** focused on **Tables** (`-$17.7K`) and **Bookcases** (`-$3.5K`).
3. **Review discounting policies above 20%** where every observed tier (`30%–80%`) shows net losses.
4. **Investigate Central Region profitability (`7.92%` margin)** relative to East (`13.48%`), South (`11.93%`), and West (`14.94%`).
5. **Target retention across the broad ~396-customer core and High/Medium tiers** (`117` customers generating `$912K` in revenue).
6. **Adopt dual Sales + Profit Margin % scorecards** so volume-only performers aren't treated equally with high-margin leaders like *Copiers* (`37.20%` margin).

---

## Automation & Performance Optimization

In [`apps-script/code.gs`](apps-script/code.gs):
- **Secure JDBC Credentials:** Stored via `PropertiesService.getScriptProperties()` (no secrets in code).
- **SQL `JSON_ARRAYAGG` Optimization:** Heavy product (`1,894` rows) and customer (`793` rows) views are serialized into single JSON payloads in MySQL (`~1.6–2.0s` query, `~0.04–0.06s` fetch), sorted explicitly in JS by `Sales_Rank`, and written in one batch `setValues()` call.
- **Range-Safe Refreshes:** Clears only automated columns (`A:G`, `A:L`, `A:K`) so Pivot Tables and helper calculations (`I+`, `N+`, `M+`) remain untouched.

---

## Repository Structure

```text
novamart-retail-sales-customer-profitability-analytics/
├── README.md
├── .gitignore
├── data/
│   ├── README.md                                  # Data dictionary & quality summary
│   └── raw/
│       └── sales_data.csv                         # 9,994-row UTF-8 dataset
├── sql/
│   ├── 01_database_setup.sql                      # Schema creation & CLI bulk load
│   ├── 02_data_quality_checks.sql                 # Completeness, uniqueness, grain, dates
│   ├── 03_kpi_and_sales_analysis.sql              # Core KPIs & sales breakdowns
│   ├── 04_profitability_and_discount_analysis.sql # Margins, discounts & loss-makers
│   ├── 05_customer_and_product_analysis.sql       # Customer & product performance matrices
│   ├── 06_time_series_analysis.sql                # Annual, quarterly, MoM & running totals
│   ├── 07_advanced_sql_analysis.sql               # Pareto, ABC tiers, YoY, rolling 3M
│   └── 08_reporting_views.sql                     # 6 SQL views powering Google Sheets
├── apps-script/
│   ├── README.md                                  # JDBC setup, timings & protected ranges
│   └── code.gs                                    # Google Apps Script reporting automation
├── dashboard/
│   ├── README.md                                  # Dashboard architecture & sheet link
│   └── screenshots/                               # Dashboard PNG captures
├── docs/
│   └── project_documentation.md                   # Complete documentation, data dictionary & methodology
└── reports/
    ├── NovaMart_Executive_Brief.pdf             # 3-page quick-scan executive summary
    └── NovaMart_Final_Project_Report.pdf        # 11-page comprehensive visual case study
```

---

## How to Reproduce

1. **Database Setup:** Execute [`sql/01_database_setup.sql`](sql/01_database_setup.sql) in MySQL 8.0+ and load `data/raw/sales_data.csv` via `LOAD DATA LOCAL INFILE`.
2. **Validate & Analyze:** Run [`sql/02_data_quality_checks.sql`](sql/02_data_quality_checks.sql) through [`sql/07_advanced_sql_analysis.sql`](sql/07_advanced_sql_analysis.sql).
3. **Create Reporting Views:** Run [`sql/08_reporting_views.sql`](sql/08_reporting_views.sql) locally and/or on your hosted Aiven MySQL instance.
4. **Automate Google Sheets:** Copy [`apps-script/code.gs`](apps-script/code.gs) into **Extensions → Apps Script**, add Aiven credentials under **Script Properties** (`AIVEN_HOST`, `AIVEN_PORT`, `AIVEN_DATABASE`, `AIVEN_USERNAME`, `AIVEN_PASSWORD`), and execute `refreshAllReports()`.

---

## Author

**Karan Kumar**
- GitHub: [karan-2028](https://github.com/karan-2028)
- LinkedIn: [karankumar107](https://www.linkedin.com/in/karankumar107/)
