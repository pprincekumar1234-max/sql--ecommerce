-- 1. Drop old table if it exists
DROP TABLE IF EXISTS OnlineRetail;

-- 2. Create new table with UTF-8 support
CREATE TABLE OnlineRetail (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT CHARACTER SET utf8mb4,   -- allow special chars
    Quantity INT,
    InvoiceDate VARCHAR(50),                  -- keep as text (dates are messy)
    UnitPrice DECIMAL(10,2),
    CustomerID INT NULL,                      -- allow NULL values
    Country VARCHAR(50)
) CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Load data from CSV (force latin1 because dataset is Windows-1252)
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/OnlineRetail.csv'
INTO TABLE OnlineRetail
CHARACTER SET latin1
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@InvoiceNo, @StockCode, @Description, @Quantity, @InvoiceDate, @UnitPrice, @CustomerID, @Country)
SET
InvoiceNo = @InvoiceNo,
StockCode = @StockCode,
Description = @Description,
Quantity = @Quantity,
InvoiceDate = @InvoiceDate,                   -- keep raw, will clean later
UnitPrice = @UnitPrice,
CustomerID = NULLIF(@CustomerID, ''),         -- blank → NULL
Country = @Country;

-- 4. (Optional) Verify load
SELECT COUNT(*) AS Total_Rows FROM OnlineRetail;
SELECT * FROM OnlineRetail LIMIT 10;


-- Remove negative or zero quantities (returns / errors):
DELETE FROM OnlineRetail WHERE Quantity <= 0;

-- Remove zero or negative prices:
DELETE FROM OnlineRetail WHERE UnitPrice <= 0;


-- Step 3: Add Useful Columns
-- Total Sales (Revenue):
ALTER TABLE OnlineRetail ADD TotalSales DECIMAL(10,2);

UPDATE OnlineRetail
SET TotalSales = Quantity * UnitPrice;


-- Year-Month for grouping:
ALTER TABLE OnlineRetail ADD InvoiceMonth VARCHAR(7);

UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%/%';

UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%-%';



-- Step 4: Exploratory Analysis
-- Now you can start asking business questions 👇
-- Top 10 products by sales:

SELECT Description, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY Description
ORDER BY Revenue DESC
LIMIT 10;

-- Top 10 customers by spending:
SELECT CustomerID, SUM(TotalSales) AS Revenue
FROM OnlineRetail
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY Revenue DESC
LIMIT 10;

-- Sales by country:
SELECT Country, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY Country
ORDER BY Revenue DESC;

-- Monthly sales trend:
SELECT InvoiceMonth, SUM(TotalSales) AS Revenue
FROM OnlineRetail
GROUP BY InvoiceMonth
ORDER BY InvoiceMonth;




-- Step 1: Data Quality Checks
-- Total rows
SELECT COUNT(*) AS TotalRows FROM OnlineRetail;

-- Missing Customer IDs
SELECT COUNT(*) AS MissingCustomerID 
FROM OnlineRetail
WHERE CustomerID IS NULL;

-- Negative or zero quantities
SELECT COUNT(*) AS NegativeOrZeroQty
FROM OnlineRetail
WHERE Quantity <= 0;

-- Zero or negative prices
SELECT COUNT(*) AS InvalidPrices
FROM OnlineRetail
WHERE UnitPrice <= 0;

-- Date range
SELECT MIN(InvoiceDate) AS StartDate, MAX(InvoiceDate) AS EndDate
FROM OnlineRetail;

-- Unique countries
SELECT COUNT(DISTINCT Country) AS TotalCountries FROM OnlineRetail;




-- -- Remove invalid quantities
DELETE FROM OnlineRetail WHERE Quantity <= 0;

-- Remove invalid prices
DELETE FROM OnlineRetail WHERE UnitPrice <= 0;

-- Optional: Remove invoices with NULL CustomerID
-- DELETE FROM OnlineRetail WHERE CustomerID IS NULL;


-- Add Total Sales column
-- If column already exists, only update values
UPDATE OnlineRetail
SET TotalSales = Quantity * UnitPrice;


-- Fill TotalSales = Quantity × UnitPrice
UPDATE OnlineRetail
SET TotalSales = Quantity * UnitPrice;

ALTER TABLE OnlineRetail ADD InvoiceMonth VARCHAR(7);

-- Convert slashed dates (mm/dd/yyyy)
UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%/%';

-- Convert dashed dates (dd-mm-yyyy)
UPDATE OnlineRetail
SET InvoiceMonth = DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'), '%Y-%m')
WHERE InvoiceDate LIKE '%-%';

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

SELECT 
    InvoiceMonth, SUM(TotalSales) AS Revenue
FROM
    OnlineRetail
GROUP BY InvoiceMonth
ORDER BY InvoiceMonth;


-- Number of Unique Customers
SELECT COUNT(DISTINCT CustomerID) AS TotalCustomers
FROM OnlineRetail
WHERE CustomerID IS NOT NULL;




SHOW TABLES;
DESCRIBE OnlineRetail;
SELECT COUNT(*) FROM OnlineRetail;
SELECT * FROM OnlineRetail LIMIT 10;







