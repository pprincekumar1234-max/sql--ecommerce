USE retaildb;

-- ✅ 1. Verify table
SELECT COUNT(*) AS TotalRows FROM OnlineRetail;

-- ✅ 2. Data Cleaning
DELETE FROM OnlineRetail WHERE Quantity <= 0;
DELETE FROM OnlineRetail WHERE UnitPrice <= 0;
-- Optional: DELETE FROM OnlineRetail WHERE CustomerID IS NULL;

-- ✅ 3. Update existing TotalSales column (no ALTER TABLE)
UPDATE OnlineRetail
SET TotalSales = Quantity * UnitPrice;

-- ✅ 4. Update InvoiceMonth (handle both date formats)
UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%/%';

UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%-%';

-- ✅ 5. Exploratory Analysis

-- Total Revenue
SELECT SUM(TotalSales) AS TotalRevenue FROM OnlineRetail;

-- Top 10 Products by Revenue
SELECT Description, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY Description
ORDER BY Revenue DESC
LIMIT 10;

-- Top 10 Customers by Spending
SELECT CustomerID, SUM(TotalSales) AS Revenue
FROM OnlineRetail
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY Revenue DESC
LIMIT 10;

-- Revenue by Country
SELECT Country, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY Country
ORDER BY Revenue DESC;

-- Monthly Sales Trend
SELECT InvoiceMonth, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY InvoiceMonth
ORDER BY InvoiceMonth;

-- Number of Unique Customers
SELECT COUNT(DISTINCT CustomerID) AS TotalCustomers
FROM OnlineRetail
WHERE CustomerID IS NOT NULL;
