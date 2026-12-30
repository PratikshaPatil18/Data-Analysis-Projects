
-- =====================================================
-- DAY 2: SQL PRACTICE - SUPERSTORE DATASET
-- Table Name: orders
-- Topics: Database Basics, SELECT, WHERE, ORDER BY,
--         Aggregate Functions, GROUP BY, HAVING, DISTINCT
-- =====================================================


-- =====================================================
-- 1. CREATE TABLE
-- =====================================================

CREATE TABLE orders (
    "Row ID" INTEGER PRIMARY KEY,
    "Order ID" TEXT,
    "Order Date" TEXT,
    "Ship Date" TEXT,
    "Ship Mode" TEXT,
    "Customer ID" TEXT,
    "Customer Name" TEXT,
    "Segment" TEXT,
    "Country" TEXT,
    "City" TEXT,
    "State" TEXT,
    "Postal Code" TEXT,
    "Region" TEXT,
    "Product ID" TEXT,
    "Category" TEXT,
    "Sub-Category" TEXT,
    "Product Name" TEXT,
    "Sales" NUMERIC,
    "Quantity" INTEGER,
    "Discount" NUMERIC,
    "Profit" NUMERIC
);


-- =====================================================
-- 2. DATABASE BASICS
-- =====================================================

-- Display first 5 records
SELECT *
FROM orders
LIMIT 5;

-- Count total rows, unique Row IDs and unique Orders
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT "Row ID") AS unique_row_ids,
    COUNT(DISTINCT "Order ID") AS unique_orders
FROM orders;


-- =====================================================
-- 3. SELECT STATEMENT
-- =====================================================

-- Select specific columns
SELECT
    "Order ID",
    "Customer Name",
    "Sales"
FROM orders
LIMIT 10;

-- Use aliases with AS
SELECT
    "Order ID",
    "Customer Name" AS customer,
    "Sales" AS total_sales
FROM orders
LIMIT 10;

-- Select all columns
SELECT *
FROM orders
LIMIT 10;


-- =====================================================
-- 4. WHERE CLAUSE
-- =====================================================

-- Filter records where Region is South
SELECT *
FROM orders
WHERE "Region" = 'South';

-- Filter using AND
SELECT
    "Order ID",
    "Customer Name",
    "Region",
    "Sales"
FROM orders
WHERE "Region" = 'West'
  AND "Sales" > 500;

-- Filter using OR
SELECT
    "Order ID",
    "Customer Name",
    "Region",
    "Sales"
FROM orders
WHERE "Region" = 'West'
   OR "Region" = 'East';

-- Filter using BETWEEN
SELECT
    "Order ID",
    "Customer Name",
    "Region",
    "Sales"
FROM orders
WHERE "Sales" BETWEEN 500 AND 1000;

-- Filter using IN
SELECT
    "Order ID",
    "Region"
FROM orders
WHERE "Region" IN ('East', 'South');

-- Filter using LIKE
-- Customer names starting with P
SELECT
    "Order ID",
    "Customer Name"
FROM orders
WHERE "Customer Name" LIKE 'P%';

-- Filter using IS NULL
SELECT *
FROM orders
WHERE "Postal Code" IS NULL;

-- Combined WHERE conditions
SELECT
    "Order ID",
    "Region",
    "Category",
    "Sales",
    "Country"
FROM orders
WHERE "Region" IN ('East', 'West')
  AND (
        "Country" = 'United States'
        OR "Country" = 'India'
      )
  AND "Sales" BETWEEN 500 AND 1000
  AND "Customer Name" LIKE 'S%';


-- =====================================================
-- 5. ORDER BY CLAUSE
-- =====================================================

-- Sort Sales from lowest to highest
SELECT
    "Order ID",
    "Sales"
FROM orders
ORDER BY "Sales" ASC
LIMIT 10;

-- Sort Sales from highest to lowest
SELECT
    "Order ID",
    "Sales"
FROM orders
ORDER BY "Sales" DESC
LIMIT 10;

-- Sort by Region and then Sales
SELECT
    "Order ID",
    "Sales",
    "Region"
FROM orders
ORDER BY "Region" ASC, "Sales" DESC
LIMIT 10;

-- Display top 5 highest sales records
SELECT
    "Order ID",
    "Customer Name",
    "Category",
    "Sales"
FROM orders
ORDER BY "Sales" DESC
LIMIT 5;


-- =====================================================
-- 6. AGGREGATE FUNCTIONS
-- =====================================================

-- SUM: Calculate total sales and profit
SELECT
    SUM("Sales") AS total_sales,
    SUM("Profit") AS total_profit
FROM orders;

-- COUNT: Count total records
SELECT
    COUNT(*) AS total_records
FROM orders;

-- AVG: Calculate average sales
SELECT
    AVG("Sales") AS avg_sales
FROM orders;

-- MIN: Find minimum sales
SELECT
    MIN("Sales") AS min_sales
FROM orders;

-- MAX: Find maximum sales
SELECT
    MAX("Sales") AS max_sales
FROM orders;

-- ROUND: Round average sales to 2 decimal places
SELECT
    ROUND(AVG("Sales"), 2) AS average_sales
FROM orders;


-- =====================================================
-- 7. GROUP BY CLAUSE
-- =====================================================

-- Calculate total sales for each Region
SELECT
    "Region",
    SUM("Sales") AS total_sales
FROM orders
GROUP BY "Region";

-- Calculate total profit for each Category
SELECT
    "Category",
    SUM("Profit") AS total_profit
FROM orders
GROUP BY "Category";

-- Count unique orders in each Category
SELECT
    "Category",
    COUNT(DISTINCT "Order ID") AS unique_orders
FROM orders
GROUP BY "Category";

-- Calculate average sales for each Region
SELECT
    "Region",
    ROUND(AVG("Sales"), 2) AS avg_sales
FROM orders
GROUP BY "Region";

-- Display Regions from highest sales to lowest
SELECT
    "Region",
    SUM("Sales") AS total_sales
FROM orders
GROUP BY "Region"
ORDER BY total_sales DESC;

-- GROUP BY using multiple columns
SELECT
    "Region",
    "Category",
    SUM("Sales") AS total_sales
FROM orders
GROUP BY
    "Region",
    "Category";


-- =====================================================
-- 8. HAVING CLAUSE
-- =====================================================

-- Display States having total sales above 50,000
SELECT
    "State",
    SUM("Sales") AS total_sales
FROM orders
GROUP BY "State"
HAVING SUM("Sales") > 50000;

-- HAVING with COUNT()
-- Regions having more than 100 unique orders
SELECT
    "Region",
    COUNT(DISTINCT "Order ID") AS total_orders
FROM orders
GROUP BY "Region"
HAVING COUNT(DISTINCT "Order ID") > 100;

-- HAVING with AVG()
-- Categories having average sales above 200
SELECT
    "Category",
    ROUND(AVG("Sales"), 2) AS avg_sales
FROM orders
GROUP BY "Category"
HAVING AVG("Sales") > 200;

-- HAVING with WHERE
-- Filter Technology records first, then filter groups
SELECT
    "Region",
    SUM("Sales") AS total_sales
FROM orders
WHERE "Category" = 'Technology'
GROUP BY "Region"
HAVING SUM("Sales") > 50000
ORDER BY total_sales DESC;

-- States with total sales above 50,000
SELECT
    "State",
    SUM("Sales") AS total_sales
FROM orders
GROUP BY "State"
HAVING SUM("Sales") > 50000;


-- =====================================================
-- 9. DISTINCT
-- =====================================================

-- Display unique Regions
SELECT DISTINCT
    "Region"
FROM orders;

-- Display unique Product Categories
SELECT DISTINCT
    "Category"
FROM orders;

-- Count unique customers
SELECT
    COUNT(DISTINCT "Customer ID") AS total_customers
FROM orders;

-- Find unique Region and Category combinations
SELECT DISTINCT
    "Region",
    "Category"
FROM orders
ORDER BY "Region";

-- Count unique customers in each Region
SELECT
    "Region",
    COUNT(DISTINCT "Customer ID") AS unique_customers
FROM orders
GROUP BY "Region"
ORDER BY unique_customers DESC;


-- =====================================================
-- END OF DAY 2 SQL PRACTICE
-- =====================================================
