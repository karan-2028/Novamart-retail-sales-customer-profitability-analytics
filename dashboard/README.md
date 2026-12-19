# NovaMart Retail Analytics Dashboard (Google Sheets)

- **Live Dashboard (View Only):** [Open NovaMart Retail Analytics Dashboard](https://docs.google.com/spreadsheets/d/1mCjYWT5U9cLYybySwWEEmlK81IWwFlz3N1TY3ZKhcxM/edit?usp=sharing)
- **Automated Backend:** Connected to Aiven Cloud MySQL (`novamart_db`) via [`../apps-script/code.gs`](../apps-script/code.gs)

---

## Workbook Architecture (7 Sheets)

| Sheet Tab | Purpose | Automated Columns | Preserved Helper / Pivot Area |
| --- | --- | --- | --- |
| `Dashboard` | Executive presentation layer (`7` KPI cards + `12` charts) | Formula/chart linked | Full sheet |
| `KPI Summary` | Single-row baseline KPI table (`vw_kpi_summary`) | `A1:G2` | None |
| `Monthly Performance` | 48-month time series (`vw_monthly_performance`) | `A:G` | `I:K` (Annual totals) & `M:O` (Calendar month totals) |
| `Category Performance` | Category rollup (`vw_category_performance`) | `A:G` | `J:L` (Sales/Profit & Margin summary helpers) |
| `Regional Performance` | Regional rollup (`vw_regional_performance`) | `A:G` | `I:K` (Regional comparison helper) |
| `Product Performance` | 1,894 ranked products (`vw_product_performance`) | `A:L` | `N:O` (Top 10 Products by Sales & Profit) |
| `Customer Performance` | 793 ranked customers & value tiers (`vw_customer_performance`) | `A:K` | `M:O` (Segment & Top 10 Customers), `R:T` (Value Tiers) |

---

## Dashboard Components

### 7 Executive KPI Cards
1. **Total Sales:** `$2,297,200.86`
2. **Total Profit:** `$286,397.02`
3. **Total Orders:** `5,009`
4. **Total Customers:** `793`
5. **Total Quantity:** `37,873`
6. **Average Order Value:** `$458.61`
7. **Profit Margin:** `12.47%`

### 12 Business Charts (3 Sections)

**Section 1 — Sales & Profit Trends**
1. Monthly Sales and Monthly Profit (48-month chronological line chart)
2. Annual Sales & Profit (`2014`–`2017`)

**Section 2 — Category & Regional Performance**
3. Profit and Sales by Product Category
4. Profit and Sales by Region
5. Profit Margin by Category
6. Profit Margin by Region

**Section 3 — Customer & Product Performance**
7. Top 10 Customers by Sales
8. Top 10 Customers by Profit
9. Top 10 Products by Profit
10. Top 10 Products by Sales
11. Sales and Profits by Customer Segment
12. Customer Value Tier Performance

---

## Dashboard Previews

### 1. Executive KPIs & Sales/Profit Trends
![Dashboard Overview and Trends](screenshots/01_dashboard_overview_and_trends.png)

### 2. Category & Regional Performance
![Category and Regional Performance](screenshots/02_category_and_regional_performance.png)

### 3. Top Customers & Top Products
![Top Customers and Products](screenshots/03_top_customers_and_products.png)

### 4. Customer Segments & Value Tiers
![Customer Segments and Value Tiers](screenshots/04_segments_and_value_tiers.png)
