function testAivenConnection() {
  let conn;
  let stmt;
  let rs;

  try {
    conn = getAivenConnection();


    const stmt = conn.createStatement();

    const rs = stmt.executeQuery(
      'SELECT DATABASE() AS db_name, VERSION() AS mysql_version'
    );

    if (rs.next()) {
      console.log('Database: ' + rs.getString('db_name'));
      console.log('MySQL Version: ' + rs.getString('mysql_version'));
    }

    rs.close();
    stmt.close();

    console.log('Aiven connection successful.');

  } catch (e) {
    console.error('Aiven connection failed: ' + e.message);
    throw e;

  } finally {
    if (conn) {
      conn.close();
    }
  }
}
//GET_AIVEN_CONNECTION
function getAivenConnection() {
  const properties = PropertiesService.getScriptProperties();

  const host = properties.getProperty('AIVEN_HOST');
  const port = properties.getProperty('AIVEN_PORT');
  const database = properties.getProperty('AIVEN_DATABASE');
  const username = properties.getProperty('AIVEN_USERNAME');
  const password = properties.getProperty('AIVEN_PASSWORD');

  if (!host || !port || !database || !username || !password) {
    throw new Error(
      'Aiven connection properties are incomplete. ' +
      'Check AIVEN_HOST, AIVEN_PORT, AIVEN_DATABASE, ' +
      'AIVEN_USERNAME and AIVEN_PASSWORD.'
    );
  }

  const url =
    'jdbc:mysql://' +
    host +
    ':' +
    port +
    '/' +
    database;

  return Jdbc.getConnection(url, username, password);
}

// 1. KPI_SUMMARY
function loadKpiSummary() {
  let conn;
  let stmt;
  let rs;
  try {
  conn = getAivenConnection();
  


    // Run the reporting view
    stmt = conn.createStatement();

    rs = stmt.executeQuery(`
      SELECT
        Total_Sales,
        Total_Profit,
        Total_Orders,
        Total_Customers,
        Total_Quantity,
        AOV,
        Profit_Margin_Percent
      FROM vw_kpi_summary
    `);

    // Get the dashboard workbook
    const spreadsheet = SpreadsheetApp.getActiveSpreadsheet();

    // Get KPI Summary tab
    const sheet = spreadsheet.getSheetByName('KPI Summary');

    if (!sheet) {
      throw new Error('Sheet "KPI Summary" was not found.');
    }

    // Clear existing contents but preserve formatting
    sheet.clearContents();

    // Column headers
    const headers = [
      'Total Sales',
      'Total Profit',
      'Total Orders',
      'Total Customers',
      'Total Quantity',
      'AOV',
      'Profit Margin %'
    ];

    sheet.getRange(1, 1, 1, headers.length).setValues([headers]);

    // Read the single KPI row
    if (rs.next()) {
      const row = [
        rs.getDouble('Total_Sales'),
        rs.getDouble('Total_Profit'),
        rs.getInt('Total_Orders'),
        rs.getInt('Total_Customers'),
        rs.getInt('Total_Quantity'),
        rs.getDouble('AOV'),
        rs.getDouble('Profit_Margin_Percent')
      ];

      sheet.getRange(2, 1, 1, row.length).setValues([row]);

      console.log('KPI Summary loaded successfully.');
      console.log('Total Sales: ' + row[0]);
      console.log('Total Profit: ' + row[1]);
      console.log('Total Orders: ' + row[2]);
      console.log('Total Customers: ' + row[3]);
    } else {
      throw new Error('vw_kpi_summary returned no rows.');
    }

  } catch (e) {

    console.error('KPI Summary load failed: ' + e.message);
    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }
  }
}

// 2.MONTHLY PERFORMANCE
function loadMonthlyPerformance() {

  let conn;
  let stmt;
  let rs;

  try {
    console.log('===== MONTHLY PERFORMANCE REFRESH STARTED =====');

    // --------------------------------------------------
    // 1. CONNECT TO AIVEN
    // --------------------------------------------------

    conn = getAivenConnection();

    stmt = conn.createStatement();

    // --------------------------------------------------
    // 2. GET MONTHLY PERFORMANCE DATA
    // --------------------------------------------------

    rs = stmt.executeQuery(`
      SELECT
        Sales_Month,
        Monthly_Sales,
        Monthly_Profit,
        Total_Orders,
        Total_Customers,
        Total_Quantity,
        Profit_Margin_Percent
      FROM vw_monthly_performance
      ORDER BY Sales_Month
    `);

    const spreadsheet =
      SpreadsheetApp.getActiveSpreadsheet();

    const sheet =
      spreadsheet.getSheetByName('Monthly Performance');

    if (!sheet) {
      throw new Error(
        'Sheet "Monthly Performance" was not found.'
      );
    }

    // --------------------------------------------------
    // 3. CLEAR ONLY A:G
    // --------------------------------------------------
    // IMPORTANT:
    // Do NOT clear the entire sheet.
    // Columns I onward contain helper calculations.

    sheet
      .getRange(
        1,
        1,
        sheet.getMaxRows(),
        7
      )
      .clearContent();

    // --------------------------------------------------
    // 4. HEADERS
    // --------------------------------------------------

    const headers = [
      'Sales Month',
      'Monthly Sales',
      'Monthly Profit',
      'Total Orders',
      'Total Customers',
      'Total Quantity',
      'Profit Margin %'
    ];

    sheet
      .getRange(
        1,
        1,
        1,
        headers.length
      )
      .setValues([headers]);

    // --------------------------------------------------
    // 5. FETCH ROWS
    // --------------------------------------------------

    const rows = [];

    while (rs.next()) {

      rows.push([
        rs.getString('Sales_Month'),
        rs.getDouble('Monthly_Sales'),
        rs.getDouble('Monthly_Profit'),
        rs.getInt('Total_Orders'),
        rs.getInt('Total_Customers'),
        rs.getInt('Total_Quantity'),
        rs.getDouble('Profit_Margin_Percent')
      ]);

    }

    if (rows.length === 0) {
      throw new Error(
        'vw_monthly_performance returned no rows.'
      );
    }

    // --------------------------------------------------
    // 6. WRITE MONTHLY DATA TO A:G
    // --------------------------------------------------

    sheet
      .getRange(
        2,
        1,
        rows.length,
        headers.length
      )
      .setValues(rows);

    // --------------------------------------------------
    // 7. VALIDATION
    // --------------------------------------------------

    console.log(
      'Monthly Performance loaded successfully.'
    );

    console.log(
      'Rows loaded: ' + rows.length
    );

    if (rows.length !== 48) {
      throw new Error(
        'Expected 48 monthly rows but received ' +
        rows.length
      );
    }

    console.log(
      'Helper area I:K preserved.'
    );

    console.log(
      '===== MONTHLY PERFORMANCE REFRESH COMPLETED ====='
    );

  } catch (e) {

    console.error(
      'Monthly Performance load failed: ' +
      e.message
    );

    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }
  }
}
// 3.vw_category_performance → Category Performance
function loadCategoryPerformance() {

  let conn;
  let stmt;
  let rs;

  try {

    console.log('===== CATEGORY PERFORMANCE REFRESH STARTED =====');

    // --------------------------------------------------
    // 1. CONNECT TO AIVEN
    // --------------------------------------------------

    conn = getAivenConnection();

    stmt = conn.createStatement();

    // --------------------------------------------------
    // 2. GET CATEGORY DATA
    // --------------------------------------------------

    rs = stmt.executeQuery(`
      SELECT
        Category,
        Total_Sales,
        Total_Profit,
        Profit_Margin_Percent,
        Total_Orders,
        Total_Customers,
        Total_Quantity
      FROM vw_category_performance
      ORDER BY Total_Sales DESC
    `);

    // --------------------------------------------------
    // 3. FETCH ROWS
    // --------------------------------------------------

    const rows = [];

    while (rs.next()) {

      rows.push([
        rs.getString('Category'),
        rs.getDouble('Total_Sales'),
        rs.getDouble('Total_Profit'),
        rs.getDouble('Profit_Margin_Percent'),
        rs.getInt('Total_Orders'),
        rs.getInt('Total_Customers'),
        rs.getInt('Total_Quantity')
      ]);

    }

    if (rows.length === 0) {
      throw new Error(
        'vw_category_performance returned no rows.'
      );
    }

    console.log(
      'Rows received: ' + rows.length
    );

    // --------------------------------------------------
    // 4. GOOGLE SHEETS
    // --------------------------------------------------

    const spreadsheet =
      SpreadsheetApp.getActiveSpreadsheet();

    const sheet =
      spreadsheet.getSheetByName('Category Performance');

    if (!sheet) {
      throw new Error(
        'Sheet "Category Performance" was not found.'
      );
    }

    // --------------------------------------------------
    // IMPORTANT:
    // Clear ONLY A:G.
    // Pivot table / helper area in I:K is preserved.
    // --------------------------------------------------

    sheet
      .getRange(
        1,
        1,
        sheet.getMaxRows(),
        7
      )
      .clearContent();

    // --------------------------------------------------
    // 5. HEADERS
    // --------------------------------------------------

    const headers = [
      'Category',
      'Total Sales',
      'Total Profit',
      'Profit Margin %',
      'Total Orders',
      'Total Customers',
      'Total Quantity'
    ];

    sheet
      .getRange(
        1,
        1,
        1,
        headers.length
      )
      .setValues([headers]);

    // --------------------------------------------------
    // 6. WRITE CATEGORY DATA
    // --------------------------------------------------

    sheet
      .getRange(
        2,
        1,
        rows.length,
        headers.length
      )
      .setValues(rows);

    // --------------------------------------------------
    // 7. FINAL VALIDATION
    // --------------------------------------------------

    console.log(
      'Category Performance loaded successfully.'
    );

    console.log(
      'Rows loaded: ' + rows.length
    );

    if (rows.length !== 3) {
      throw new Error(
        'Expected 3 categories but received ' +
        rows.length
      );
    }

    console.log(
      'Pivot/helper area I:K preserved.'
    );

    console.log(
      '===== CATEGORY PERFORMANCE REFRESH COMPLETED ====='
    );

  } catch (e) {

    console.error(
      'Category Performance load failed: ' +
      e.message
    );

    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }

  }
}
// 4.REGIONAL_PERFORMANCE
function loadRegionalPerformance() {

  let conn;
  let stmt;
  let rs;

  try {

    console.log('===== REGIONAL PERFORMANCE REFRESH STARTED =====');

    // --------------------------------------------------
    // 1. CONNECT TO AIVEN
    // --------------------------------------------------

    conn = getAivenConnection();

    stmt = conn.createStatement();

    // --------------------------------------------------
    // 2. GET REGIONAL DATA
    // --------------------------------------------------

    rs = stmt.executeQuery(`
      SELECT
        Region,
        Total_Sales,
        Total_Profit,
        Profit_Margin_Percent,
        Total_Orders,
        Total_Customers,
        Total_Quantity
      FROM vw_regional_performance
      ORDER BY Total_Sales DESC
    `);

    // --------------------------------------------------
    // 3. FETCH ROWS
    // --------------------------------------------------

    const rows = [];

    while (rs.next()) {

      rows.push([
        rs.getString('Region'),
        rs.getDouble('Total_Sales'),
        rs.getDouble('Total_Profit'),
        rs.getDouble('Profit_Margin_Percent'),
        rs.getInt('Total_Orders'),
        rs.getInt('Total_Customers'),
        rs.getInt('Total_Quantity')
      ]);

    }

    if (rows.length === 0) {
      throw new Error(
        'vw_regional_performance returned no rows.'
      );
    }

    console.log(
      'Rows received: ' + rows.length
    );

    // --------------------------------------------------
    // 4. GOOGLE SHEETS
    // --------------------------------------------------

    const spreadsheet =
      SpreadsheetApp.getActiveSpreadsheet();

    const sheet =
      spreadsheet.getSheetByName('Regional Performance');

    if (!sheet) {
      throw new Error(
        'Sheet "Regional Performance" was not found.'
      );
    }

    // --------------------------------------------------
    // IMPORTANT:
    // Clear ONLY columns A:G.
    //
    // Any Pivot Table / helper table in I:K,
    // or any other columns outside A:G,
    // will NOT be deleted.
    // --------------------------------------------------

    sheet
      .getRange(
        1,
        1,
        sheet.getMaxRows(),
        7
      )
      .clearContent();

    // --------------------------------------------------
    // 5. HEADERS
    // --------------------------------------------------

    const headers = [
      'Region',
      'Total Sales',
      'Total Profit',
      'Profit Margin %',
      'Total Orders',
      'Total Customers',
      'Total Quantity'
    ];

    sheet
      .getRange(
        1,
        1,
        1,
        headers.length
      )
      .setValues([headers]);

    // --------------------------------------------------
    // 6. WRITE REGIONAL DATA
    // --------------------------------------------------

    sheet
      .getRange(
        2,
        1,
        rows.length,
        headers.length
      )
      .setValues(rows);

    // --------------------------------------------------
    // 7. FINAL VALIDATION
    // --------------------------------------------------

    console.log(
      'Regional Performance loaded successfully.'
    );

    console.log(
      'Rows loaded: ' + rows.length
    );

    if (rows.length !== 4) {
      throw new Error(
        'Expected 4 regions but received ' +
        rows.length
      );
    }

    console.log(
      'Pivot/helper area outside A:G preserved.'
    );

    console.log(
      '===== REGIONAL PERFORMANCE REFRESH COMPLETED ====='
    );

  } catch (e) {

    console.error(
      'Regional Performance load failed: ' +
      e.message
    );

    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }

  }
}

//5.vw_product_performance → Product Performance
function loadProductPerformance() {
  let conn;
  let stmt;
  let rs;

  try {
    console.log('===== PRODUCT PERFORMANCE REFRESH STARTED =====');

    // --------------------------------------------------
    // 1. CONNECT TO AIVEN
    // --------------------------------------------------

    conn = getAivenConnection();

    stmt = conn.createStatement();

    // --------------------------------------------------
    // 2. GET PRODUCT DATA AS ONE JSON RESULT
    // --------------------------------------------------

    const startQuery = new Date();

    rs = stmt.executeQuery(`
      SELECT JSON_ARRAYAGG(
        JSON_OBJECT(
          'Product_ID', \`Product ID\`,
          'Product_Name', \`Product Name\`,
          'Category', Category,
          'Sub_Category', \`Sub-Category\`,
          'Total_Sales', Total_Sales,
          'Total_Profit', Total_Profit,
          'Profit_Margin_Percent', Profit_Margin_Percent,
          'Total_Orders', Total_Orders,
          'Total_Customers', Total_Customers,
          'Total_Quantity', Total_Quantity,
          'Sales_Rank', Sales_Rank,
          'Profit_Rank', Profit_Rank
        )
      ) AS Product_Data
      FROM (
        SELECT
          \`Product ID\`,
          \`Product Name\`,
          Category,
          \`Sub-Category\`,
          Total_Sales,
          Total_Profit,
          Profit_Margin_Percent,
          Total_Orders,
          Total_Customers,
          Total_Quantity,
          Sales_Rank,
          Profit_Rank
        FROM vw_product_performance
        ORDER BY Sales_Rank
      ) AS products
    `);

    const endQuery = new Date();

    console.log(
      'SQL query time: ' +
      ((endQuery - startQuery) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 3. FETCH ONE JSON VALUE
    // --------------------------------------------------

    const startFetch = new Date();

    let jsonData = '';

    if (rs.next()) {
      jsonData = rs.getString('Product_Data');
    }

    const endFetch = new Date();

    console.log(
      'JSON fetch time: ' +
      ((endFetch - startFetch) / 1000) +
      ' seconds'
    );

    if (!jsonData) {
      throw new Error(
        'vw_product_performance returned no data.'
      );
    }

    // --------------------------------------------------
    // 4. PARSE JSON
    // --------------------------------------------------

    const startParse = new Date();

    const products = JSON.parse(jsonData);

    const endParse = new Date();

    console.log(
      'JSON parse time: ' +
      ((endParse - startParse) / 1000) +
      ' seconds'
    );

    console.log(
      'Products received: ' + products.length
    );

    if (products.length === 0) {
      throw new Error(
        'vw_product_performance returned zero products.'
      );
    }

    // --------------------------------------------------
    // 5. EXPLICITLY SORT PRODUCTS BY SALES RANK
    // --------------------------------------------------
    // JSON_ARRAYAGG does not guarantee that the final
    // JSON array order will match the subquery ORDER BY.
    //
    // Therefore, we explicitly sort the parsed objects
    // in Apps Script using Sales_Rank.

    const startSort = new Date();

    products.sort(function(a, b) {
      return Number(a.Sales_Rank) - Number(b.Sales_Rank);
    });

    const endSort = new Date();

    console.log(
      'Sales Rank sorting time: ' +
      ((endSort - startSort) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 6. VALIDATE SALES RANK ORDER
    // --------------------------------------------------

    if (Number(products[0].Sales_Rank) !== 1) {
      throw new Error(
        'Product ordering validation failed. First Sales Rank is ' +
        products[0].Sales_Rank
      );
    }

    if (
      Number(products[products.length - 1].Sales_Rank) !==
      products.length
    ) {
      throw new Error(
        'Product ordering validation failed. Last Sales Rank is ' +
        products[products.length - 1].Sales_Rank
      );
    }

    console.log(
      'First product after sorting: ' +
      products[0].Product_Name +
      ' | Sales Rank: ' +
      products[0].Sales_Rank
    );

    console.log(
      'Last product after sorting: ' +
      products[products.length - 1].Product_Name +
      ' | Sales Rank: ' +
      products[products.length - 1].Sales_Rank
    );

    // --------------------------------------------------
    // 7. CONVERT JSON OBJECTS INTO SHEET ROWS
    // --------------------------------------------------

    const startTransform = new Date();

    const rows = products.map(function(product) {
      return [
        product.Product_ID,
        product.Product_Name,
        product.Category,
        product.Sub_Category,
        product.Total_Sales,
        product.Total_Profit,
        product.Profit_Margin_Percent,
        product.Total_Orders,
        product.Total_Customers,
        product.Total_Quantity,
        product.Sales_Rank,
        product.Profit_Rank
      ];
    });

    const endTransform = new Date();

    console.log(
      'Data transformation time: ' +
      ((endTransform - startTransform) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 8. GOOGLE SHEETS
    // --------------------------------------------------

    const startSheet = new Date();

    const spreadsheet =
      SpreadsheetApp.getActiveSpreadsheet();

    const sheet =
      spreadsheet.getSheetByName('Product Performance');

    if (!sheet) {
      throw new Error(
        'Sheet "Product Performance" was not found.'
      );
    }

    // Clear ONLY Product Performance data area A:L
// Pivot tables / helper data starting from N are preserved
const lastRow = Math.max(sheet.getLastRow(), rows.length + 1);

sheet
  .getRange(
    1,
    1,
    lastRow,
    12
  )
  .clearContent();

    const headers = [
      'Product ID',
      'Product Name',
      'Category',
      'Sub-Category',
      'Total Sales',
      'Total Profit',
      'Profit Margin %',
      'Total Orders',
      'Total Customers',
      'Total Quantity',
      'Sales Rank',
      'Profit Rank'
    ];

    sheet
      .getRange(1, 1, 1, headers.length)
      .setValues([headers]);

    // Write all products in one batch
    sheet
      .getRange(
        2,
        1,
        rows.length,
        headers.length
      )
      .setValues(rows);

    const endSheet = new Date();

    console.log(
      'Google Sheets write time: ' +
      ((endSheet - startSheet) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 9. FINAL VALIDATION
    // --------------------------------------------------

    console.log(
      'Rows loaded into Product Performance: ' +
      rows.length
    );

    if (rows.length !== 1894) {
      throw new Error(
        'Expected 1894 products but received ' +
        rows.length
      );
    }

    console.log(
      '===== PRODUCT PERFORMANCE REFRESH COMPLETED ====='
    );

  } catch (e) {

    console.error(
      'Product Performance load failed: ' +
      e.message
    );

    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }
  }
}
//6.Customer Performance - vw_customer_performance 
function loadCustomerPerformance() {
  let conn;
  let stmt;
  let rs;

  try {
    console.log('===== CUSTOMER PERFORMANCE REFRESH STARTED =====');

    // --------------------------------------------------
    // 1. CONNECT TO AIVEN
    // --------------------------------------------------

    conn = getAivenConnection();

    stmt = conn.createStatement();

    // --------------------------------------------------
    // 2. GET CUSTOMER DATA AS ONE JSON RESULT
    // --------------------------------------------------

    const startQuery = new Date();

    rs = stmt.executeQuery(`
      SELECT JSON_ARRAYAGG(
        JSON_OBJECT(
          'Customer_ID', \`Customer ID\`,
          'Customer_Name', \`Customer Name\`,
          'Segment', Segment,
          'Total_Orders', Total_Orders,
          'Total_Sales', Total_Sales,
          'Total_Profit', Total_Profit,
          'Total_Quantity', Total_Quantity,
          'Profit_Margin_Percent', Profit_Margin_Percent,
          'Sales_Rank', Sales_Rank,
          'Profit_Rank', Profit_Rank,
          'Customer_Value_Tier', Customer_Value_Tier
        )
      ) AS Customer_Data
      FROM (
        SELECT
          \`Customer ID\`,
          \`Customer Name\`,
          Segment,
          Total_Orders,
          Total_Sales,
          Total_Profit,
          Total_Quantity,
          Profit_Margin_Percent,
          Sales_Rank,
          Profit_Rank,
          Customer_Value_Tier
        FROM vw_customer_performance
        ORDER BY Sales_Rank
      ) AS customers
    `);

    const endQuery = new Date();

    console.log(
      'SQL query time: ' +
      ((endQuery - startQuery) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 3. FETCH ONE JSON RESULT
    // --------------------------------------------------

    const startFetch = new Date();

    let jsonData = '';

    if (rs.next()) {
      jsonData = rs.getString('Customer_Data');
    }

    const endFetch = new Date();

    console.log(
      'JSON fetch time: ' +
      ((endFetch - startFetch) / 1000) +
      ' seconds'
    );

    if (!jsonData) {
      throw new Error(
        'vw_customer_performance returned no data.'
      );
    }

    // --------------------------------------------------
    // 4. PARSE JSON
    // --------------------------------------------------

    const startParse = new Date();

    const customers = JSON.parse(jsonData);

    const endParse = new Date();

    console.log(
      'JSON parse time: ' +
      ((endParse - startParse) / 1000) +
      ' seconds'
    );

    console.log(
      'Customers received: ' + customers.length
    );

    if (customers.length === 0) {
      throw new Error(
        'vw_customer_performance returned zero customers.'
      );
    }

    // --------------------------------------------------
    // 5. EXPLICITLY SORT CUSTOMERS BY SALES RANK
    // --------------------------------------------------
    // JSON_ARRAYAGG does not guarantee that the final
    // JSON array order will match the subquery ORDER BY.
    //
    // Therefore, explicitly sort the parsed JSON
    // objects by Sales_Rank in Apps Script.

    const startSort = new Date();

    customers.sort(function(a, b) {
      return Number(a.Sales_Rank) - Number(b.Sales_Rank);
    });

    const endSort = new Date();

    console.log(
      'Sales Rank sorting time: ' +
      ((endSort - startSort) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 6. VALIDATE SALES RANK ORDER
    // --------------------------------------------------

    if (Number(customers[0].Sales_Rank) !== 1) {
      throw new Error(
        'Customer ordering validation failed. First Sales Rank is ' +
        customers[0].Sales_Rank
      );
    }

    if (
      Number(customers[customers.length - 1].Sales_Rank) !==
      customers.length
    ) {
      throw new Error(
        'Customer ordering validation failed. Last Sales Rank is ' +
        customers[customers.length - 1].Sales_Rank
      );
    }

    console.log(
      'First customer after sorting: ' +
      customers[0].Customer_Name +
      ' | Sales Rank: ' +
      customers[0].Sales_Rank
    );

    console.log(
      'Last customer after sorting: ' +
      customers[customers.length - 1].Customer_Name +
      ' | Sales Rank: ' +
      customers[customers.length - 1].Sales_Rank
    );

    // --------------------------------------------------
    // 7. CONVERT JSON OBJECTS INTO SHEET ROWS
    // --------------------------------------------------

    const startTransform = new Date();

    const rows = customers.map(function(customer) {
      return [
        customer.Customer_ID,
        customer.Customer_Name,
        customer.Segment,
        customer.Total_Orders,
        customer.Total_Sales,
        customer.Total_Profit,
        customer.Total_Quantity,
        customer.Profit_Margin_Percent,
        customer.Sales_Rank,
        customer.Profit_Rank,
        customer.Customer_Value_Tier
      ];
    });

    const endTransform = new Date();

    console.log(
      'Data transformation time: ' +
      ((endTransform - startTransform) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 8. GOOGLE SHEETS
    // --------------------------------------------------

    const startSheet = new Date();

    const spreadsheet =
      SpreadsheetApp.getActiveSpreadsheet();

    const sheet =
      spreadsheet.getSheetByName('Customer Performance');

    if (!sheet) {
      throw new Error(
        'Sheet "Customer Performance" was not found.'
      );
    }

// Clear only customer data area A:K
// This preserves the Pivot Table and helper data in M:O
const lastRow = Math.max(sheet.getLastRow(), rows.length + 1);

sheet
  .getRange(
    1,
    1,
    lastRow,
    11
  )
  .clearContent();
    const headers = [
      'Customer ID',
      'Customer Name',
      'Segment',
      'Total Orders',
      'Total Sales',
      'Total Profit',
      'Total Quantity',
      'Profit Margin %',
      'Sales Rank',
      'Profit Rank',
      'Customer Value Tier'
    ];

    sheet
      .getRange(1, 1, 1, headers.length)
      .setValues([headers]);

    // Write all customers in one batch
    sheet
      .getRange(
        2,
        1,
        rows.length,
        headers.length
      )
      .setValues(rows);

    const endSheet = new Date();

    console.log(
      'Google Sheets write time: ' +
      ((endSheet - startSheet) / 1000) +
      ' seconds'
    );

    // --------------------------------------------------
    // 9. FINAL VALIDATION
    // --------------------------------------------------

    console.log(
      'Rows loaded into Customer Performance: ' +
      rows.length
    );

    if (rows.length !== 793) {
      throw new Error(
        'Expected 793 customers but received ' +
        rows.length
      );
    }

    console.log(
      '===== CUSTOMER PERFORMANCE REFRESH COMPLETED ====='
    );

  } catch (e) {

    console.error(
      'Customer Performance load failed: ' +
      e.message
    );

    throw e;

  } finally {

    if (rs) {
      rs.close();
    }

    if (stmt) {
      stmt.close();
    }

    if (conn) {
      conn.close();
    }
  }
}

//test function
function testSecureAivenConnection() {
  let conn;

  try {
    conn = getAivenConnection();

    const stmt = conn.createStatement();

    const rs = stmt.executeQuery(
      'SELECT DATABASE() AS db_name, VERSION() AS mysql_version'
    );

    if (rs.next()) {
      console.log('Database: ' + rs.getString('db_name'));
      console.log('MySQL Version: ' + rs.getString('mysql_version'));
    }

    rs.close();
    stmt.close();

    console.log('Secure Aiven connection successful.');

  } catch (e) {

    console.error(
      'Secure Aiven connection failed: ' + e.message
    );

    throw e;

  } finally {

    if (conn) {
      conn.close();
    }
  }
}

// refreshAllReports() function
function refreshCoreReports() {
  console.log('===== Core Report Refresh Started =====');

  try {
    console.log('1/4 Loading KPI Summary...');
    loadKpiSummary();

    console.log('2/4 Loading Monthly Performance...');
    loadMonthlyPerformance();

    console.log('3/4 Loading Category Performance...');
    loadCategoryPerformance();

    console.log('4/4 Loading Regional Performance...');
    loadRegionalPerformance();

    console.log('===== Core Report Refresh Completed Successfully =====');

  } catch (e) {
    console.error('===== Core Report Refresh FAILED =====');
    console.error(e.message);
    throw e;
  }
}


function refreshProductReport() {
  console.log('===== Product Report Refresh Started =====');

  try {
    loadProductPerformance();

    console.log('===== Product Report Refresh Completed Successfully =====');

  } catch (e) {
    console.error('===== Product Report Refresh FAILED =====');
    console.error(e.message);
    throw e;
  }
}


function refreshCustomerReport() {
  console.log('===== Customer Report Refresh Started =====');

  try {
    loadCustomerPerformance();

    console.log('===== Customer Report Refresh Completed Successfully =====');

  } catch (e) {
    console.error('===== Customer Report Refresh FAILED =====');
    console.error(e.message);
    throw e;
  }
}

function refreshAllReports() {
  console.log('========================================');
  console.log('===== ALL REPORTS REFRESH STARTED =====');
  console.log('========================================');

  try {

    // --------------------------------------------------
    // 1. CORE REPORTS
    // --------------------------------------------------

    console.log('1/3 Starting Core Reports...');

    refreshCoreReports();

    console.log('1/3 Core Reports completed successfully.');

    // --------------------------------------------------
    // 2. PRODUCT REPORT
    // --------------------------------------------------

    console.log('2/3 Starting Product Report...');

    refreshProductReport();

    console.log('2/3 Product Report completed successfully.');

    // --------------------------------------------------
    // 3. CUSTOMER REPORT
    // --------------------------------------------------

    console.log('3/3 Starting Customer Report...');

    refreshCustomerReport();

    console.log('3/3 Customer Report completed successfully.');

    // --------------------------------------------------
    // FINAL
    // --------------------------------------------------

    console.log('========================================');
    console.log('===== ALL REPORTS REFRESH COMPLETED =====');
    console.log('========================================');

  } catch (e) {

    console.error(
      'ALL REPORTS REFRESH FAILED: ' + e.message
    );

    throw e;
  }
}