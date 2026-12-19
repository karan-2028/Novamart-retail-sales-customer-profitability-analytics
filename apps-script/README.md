# Google Apps Script — Automated Cloud Reporting (`code.gs`)

This folder contains the Google Apps Script automation ([`code.gs`](code.gs)) that connects **Google Sheets** to the **Aiven Cloud MySQL** database via JDBC and refreshes all reporting tabs for the **NovaMart Retail Analytics Dashboard**.

---

## Architecture & Security

```text
Aiven Cloud MySQL 8.4.8 (novamart_db)
   ├── 6 SQL Reporting Views (vw_kpi_summary ... vw_customer_performance)
   ▼  JDBC over SSL (credentials stored in Script Properties)
Google Apps Script (code.gs)
   ├── Core Reports (4 views via standard JDBC cursor)
   ├── Heavy Reports (2 views via SQL JSON_ARRAYAGG + JS sort)
   ▼  Range-safe updates (protects Pivot Tables & helper ranges)
Google Sheets ("NovaMart Retail Analytics Dashboard")
```

- **Zero Hardcoded Credentials:** `getAivenConnection()` reads `AIVEN_HOST`, `AIVEN_PORT`, `AIVEN_DATABASE`, `AIVEN_USERNAME`, and `AIVEN_PASSWORD` from `PropertiesService.getScriptProperties()`.
- **Fail-Fast Validation:** Throws explicit errors if script properties are missing, if target sheet tabs do not exist, or if row counts / `Sales_Rank` ordering fail validation (`48` months, `3` categories, `4` regions, `1,894` products, `793` customers).

---

## Performance Optimization (`JSON_ARRAYAGG`)

Fetching `1,894` product rows and `793` customer rows cell-by-cell over JDBC initially caused slow refreshes and execution timeouts.

To solve this, `loadProductPerformance()` and `loadCustomerPerformance()`:
1. Aggregate the entire SQL view output into a single JSON array payload in MySQL using `JSON_ARRAYAGG(JSON_OBJECT(...))`.
2. Fetch that single string over JDBC (`~0.04–0.06s`), parse it in JavaScript (`~0.001–0.007s`), and explicitly sort by `Sales_Rank` (because `JSON_ARRAYAGG` does not guarantee preserving subquery `ORDER BY`).
3. Write the full 2D array to Google Sheets in a single batch `setValues()` call.

| Report | SQL Query | JSON Fetch | JSON Parse | Sheet Write |
| --- | ---: | ---: | ---: | ---: |
| Product Performance (`1,894` rows) | ~2.007s | ~0.062s | ~0.007s | ~11.98s |
| Customer Performance (`793` rows) | ~1.601s | ~0.041s | ~0.001s | ~2.234s |

---

## Protected Helper & Pivot Ranges

Each sheet keeps Pivot Tables and helper tables beside the automated data table. The script clears **only** the live output columns so downstream dashboard charts are never wiped:

| Function | Target View | Sheet Tab | Cleared / Written Range | Preserved Helper Area |
| --- | --- | --- | --- | --- |
| `loadKpiSummary()` | `vw_kpi_summary` | `KPI Summary` | `A1:G2` (full sheet clear) | None |
| `loadMonthlyPerformance()` | `vw_monthly_performance` | `Monthly Performance` | `A:G` | `I` onward (Year & Month pivots) |
| `loadCategoryPerformance()` | `vw_category_performance` | `Category Performance` | `A:G` | `I` onward (Category pivots) |
| `loadRegionalPerformance()` | `vw_regional_performance` | `Regional Performance` | `A:G` | `I` onward (Region pivot) |
| `loadProductPerformance()` | `vw_product_performance` | `Product Performance` | `A:L` | `N` onward (Top 10 Sales/Profit) |
| `loadCustomerPerformance()` | `vw_customer_performance` | `Customer Performance` | `A:K` | `M` onward (Segment, Tiers, Top 10) |

---

## Setup Instructions (To Reproduce)

1. Open your Google Sheet and go to **Extensions → Apps Script**.
2. Paste [`code.gs`](code.gs) into the script editor.
3. Open **Project Settings → Script Properties** and add:
   - `AIVEN_HOST`
   - `AIVEN_PORT` (e.g., `22318`)
   - `AIVEN_DATABASE` (`novamart_db`)
   - `AIVEN_USERNAME`
   - `AIVEN_PASSWORD`
4. Run `testAivenConnection()` to verify SSL JDBC connectivity.
5. Run `refreshAllReports()` (or individual wrappers `refreshCoreReports()`, `refreshProductReport()`, `refreshCustomerReport()`) to populate all reporting tabs.
