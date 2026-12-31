
/*
============================================================
              DAY 3 - ADVANCED SQL
============================================================

Database : Chinook
SQL      : PostgreSQL

Topics Covered:
1. Database Inspection
2. INNER JOIN
3. LEFT JOIN
4. Subqueries
5. Common Table Expressions (CTEs)
6. CASE WHEN
7. Window Functions
8. Ranking Functions
9. Date and Time Functions

Purpose:
Practice advanced SQL queries using real-world business
scenarios such as customer spending, invoices, revenue,
employee analysis, and sales performance.

============================================================
*/


/*
============================================================
0. DATABASE INSPECTION
============================================================

Description:
Inspect database tables and records before starting
data analysis.
*/


-- Practical 1: Check all tables in the database
-- Description: Displays all tables available in the public schema.

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;


-- Practical 2: Count total customers
-- Description: Counts the total number of customers.

SELECT COUNT(*) AS total_customers
FROM customer;


-- Practical 3: Count total invoices
-- Description: Counts the total number of invoices.

SELECT COUNT(*) AS total_invoices
FROM invoice;


-- Practical 4: Display first 5 customers
-- Description: Retrieves a sample of five customer records.

SELECT *
FROM customer
LIMIT 5;


-- Practical 5: Display first 5 invoices
-- Description: Retrieves a sample of five invoice records.

SELECT *
FROM invoice
LIMIT 5;


/*
============================================================
1. INNER JOIN
============================================================

Description:
INNER JOIN combines records from two tables when matching
values exist in both tables.

Business Use:
Retrieve customer purchase details and analyze spending.
*/


-- Practical 1: Customer and invoice details
-- Description: Displays customer information along with their invoices.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    i.invoice_id,
    i.invoice_date,
    i.total
FROM customer c
INNER JOIN invoice i
    ON c.customer_id = i.customer_id
ORDER BY c.customer_id;


-- Practical 2: Calculate total spending per customer
-- Description: Calculates the total amount spent by each customer.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(i.total) AS total_spending
FROM customer c
INNER JOIN invoice i
    ON c.customer_id = i.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spending DESC;


-- Practical 3: Find invoices greater than $5
-- Description: Displays customers whose invoice amount exceeds $5.

SELECT
    c.first_name,
    c.last_name,
    i.invoice_id,
    i.total
FROM customer c
INNER JOIN invoice i
    ON c.customer_id = i.customer_id
WHERE i.total > 5
ORDER BY i.total DESC;


/*
============================================================
2. LEFT JOIN
============================================================

Description:
LEFT JOIN returns all records from the left table and
matching records from the right table. If no match exists,
NULL values are returned.

Business Use:
Identify customers without purchases and count customer
transactions.
*/


-- Practical 1: Display all customers and their invoices
-- Description: Shows every customer, including those without invoices.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    i.invoice_id,
    i.total
FROM customer c
LEFT JOIN invoice i
    ON c.customer_id = i.customer_id
ORDER BY c.customer_id;


-- Practical 2: Find customers with zero purchases
-- Description: Identifies customers who have never purchased anything.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customer c
LEFT JOIN invoice i
    ON c.customer_id = i.customer_id
WHERE i.invoice_id IS NULL;


-- Practical 3: Count customers supported by each employee
-- Description: Counts the number of customers assigned to each employee.

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    COUNT(c.customer_id) AS total_customers
FROM employee e
LEFT JOIN customer c
    ON e.employee_id = c.support_rep_id
GROUP BY
    e.employee_id,
    e.first_name,
    e.last_name
ORDER BY total_customers DESC;


-- Practical 4: Count invoices for every customer
-- Description: Calculates the number of invoices for each customer.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(i.invoice_id) AS total_invoices
FROM customer c
LEFT JOIN invoice i
    ON c.customer_id = i.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_invoices DESC;


/*
============================================================
3. SUBQUERIES
============================================================

Description:
A subquery is a SQL query written inside another query.
It helps filter, compare, and analyze data using the
results of another query.

Business Use:
Find above-average products, purchasing customers,
and high-spending customers.
*/


-- Practical 1: Tracks costing more than average price
-- Description: Finds tracks whose unit price exceeds the average track price.

SELECT
    track_id,
    name,
    unit_price
FROM track
WHERE unit_price > (
    SELECT AVG(unit_price)
    FROM track
)
ORDER BY unit_price DESC;


-- Practical 2: Find customers who have purchased something
-- Description: Uses IN with a subquery to identify customers with invoices.

SELECT
    customer_id,
    first_name,
    last_name
FROM customer
WHERE customer_id IN (
    SELECT customer_id
    FROM invoice
)
ORDER BY first_name;


-- Practical 3: Find customers whose spending is above average
-- Description: Compares each customer's total spending with average
-- customer spending across the entire database.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(i.total) AS total_spending
FROM customer c
INNER JOIN invoice i
    ON c.customer_id = i.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(i.total) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT
            SUM(total) AS customer_total
        FROM invoice
        GROUP BY customer_id
    ) AS spending
)
ORDER BY total_spending DESC;


/*
============================================================
4. COMMON TABLE EXPRESSIONS (CTEs)
============================================================

Description:
CTE stands for Common Table Expression. It creates a
temporary named result using the WITH keyword that can
be referenced inside the main SQL query.

Basic Syntax:

WITH cte_name AS
(
    SELECT columns
    FROM table_name
)
SELECT *
FROM cte_name;

Business Use:
Simplify complex queries and organize multi-step analysis.
*/


-- Practical 1: Customers spending more than $40
-- Description: Creates a customer spending summary and filters
-- customers whose total spending exceeds $40.

WITH customer_spending AS
(
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(i.total) AS total_spending
    FROM customer c
    INNER JOIN invoice i
        ON c.customer_id = i.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT *
FROM customer_spending
WHERE total_spending > 40
ORDER BY total_spending DESC;


-- Practical 2: Calculate total spending per customer
-- Description: Uses a CTE to calculate and display customer spending.

WITH customer_spending AS
(
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(i.total) AS total_spending
    FROM customer c
    INNER JOIN invoice i
        ON c.customer_id = i.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT *
FROM customer_spending
ORDER BY total_spending DESC;


-- Practical 3: Multiple CTEs
-- Description: Uses two CTEs to identify customers spending
-- more than the average customer spending.

WITH customer_spending AS
(
    SELECT
        customer_id,
        SUM(total) AS total_spending
    FROM invoice
    GROUP BY customer_id
),

average_spending AS
(
    SELECT
        AVG(total_spending) AS avg_spending
    FROM customer_spending
)

SELECT
    cs.customer_id,
    cs.total_spending,
    av.avg_spending
FROM customer_spending cs
CROSS JOIN average_spending av
WHERE cs.total_spending > av.avg_spending
ORDER BY cs.total_spending DESC;


/*
============================================================
5. CASE WHEN
============================================================

Description:
CASE WHEN applies conditional logic in SQL, similar to
if-else statements in Java and Python.

Business Use:
Categorize customers based on spending and employees
based on experience.
*/


-- Practical 1: Categorize customers by spending
-- Description: Classifies customers into High, Medium,
-- and Low spending categories.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(i.total) AS total_spending,

    CASE
        WHEN SUM(i.total) >= 100 THEN 'High'
        WHEN SUM(i.total) >= 50 THEN 'Medium'
        ELSE 'Low'
    END AS spending_category

FROM customer c
INNER JOIN invoice i
    ON c.customer_id = i.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spending DESC;


-- Practical 2: Employee experience categories
-- Description: Classifies employees as Senior, Mid-Level,
-- or Junior based on their hiring year.

SELECT
    employee_id,
    first_name,
    last_name,
    hire_date,

    CASE
        WHEN EXTRACT(YEAR FROM hire_date) <= 2003
            THEN 'Senior'
        WHEN EXTRACT(YEAR FROM hire_date) <= 2005
            THEN 'Mid-Level'
        ELSE 'Junior'
    END AS employee_category

FROM employee
ORDER BY hire_date;


-- Practical 3: Count customers in each spending category
-- Description: Uses multiple CTEs and CASE WHEN to count
-- customers belonging to each spending category.

WITH customer_spending AS
(
    SELECT
        c.customer_id,
        SUM(i.total) AS total_spending
    FROM customer c
    INNER JOIN invoice i
        ON c.customer_id = i.customer_id
    GROUP BY c.customer_id
),

categorized_customers AS
(
    SELECT
        customer_id,
        total_spending,

        CASE
            WHEN total_spending >= 100 THEN 'High'
            WHEN total_spending >= 50 THEN 'Medium'
            ELSE 'Low'
        END AS spending_category

    FROM customer_spending
)

SELECT
    spending_category,
    COUNT(*) AS total_customers
FROM categorized_customers
GROUP BY spending_category
ORDER BY total_customers DESC;


/*
============================================================
6. WINDOW FUNCTIONS
============================================================

Description:
Window functions perform calculations across related rows
without combining individual records into a single row.

Important Concepts:

PARTITION BY : Divides records into groups.
ORDER BY    : Defines the order of records.
OVER()      : Defines the window of calculation.

Business Use:
Calculate customer totals, averages, invoice counts,
running totals, and transaction comparisons.
*/


-- Practical 1: Find maximum invoice per customer
-- Description: Displays each invoice along with the maximum
-- invoice amount for that customer's group.

SELECT
    invoice_id,
    customer_id,
    total,

    MAX(total) OVER(
        PARTITION BY customer_id
    ) AS maximum_invoice

FROM invoice
ORDER BY customer_id;


-- Practical 2: All important window functions in one query
-- Description: Combines aggregate, ranking, navigation,
-- and running-total window functions for invoice analysis.

SELECT
    invoice_id,
    customer_id,
    invoice_date,
    total,

    -- 1. SUM: Total spending per customer
    SUM(total) OVER(
        PARTITION BY customer_id
    ) AS customer_total,

    -- 2. AVG: Average invoice value per customer
    ROUND(
        AVG(total) OVER(
            PARTITION BY customer_id
        ), 2
    ) AS customer_average,

    -- 3. COUNT: Number of invoices per customer
    COUNT(*) OVER(
        PARTITION BY customer_id
    ) AS invoice_count,

    -- 4. MIN: Minimum invoice per customer
    MIN(total) OVER(
        PARTITION BY customer_id
    ) AS minimum_invoice,

    -- 5. MAX: Maximum invoice per customer
    MAX(total) OVER(
        PARTITION BY customer_id
    ) AS maximum_invoice,

    -- 6. ROW_NUMBER: Unique invoice numbering per customer
    ROW_NUMBER() OVER(
        PARTITION BY customer_id
        ORDER BY invoice_date, invoice_id
    ) AS row_number,

    -- 7. RANK: Rank invoices by amount with possible gaps
    RANK() OVER(
        PARTITION BY customer_id
        ORDER BY total DESC
    ) AS invoice_rank,

    -- 8. DENSE_RANK: Rank invoices without gaps
    DENSE_RANK() OVER(
        PARTITION BY customer_id
        ORDER BY total DESC
    ) AS dense_rank,

    -- 9. LAG: Previous invoice amount
    LAG(total) OVER(
        PARTITION BY customer_id
        ORDER BY invoice_date, invoice_id
    ) AS previous_invoice,

    -- 10. LEAD: Next invoice amount
    LEAD(total) OVER(
        PARTITION BY customer_id
        ORDER BY invoice_date, invoice_id
    ) AS next_invoice,

    -- 11. Running total: Cumulative spending per customer
    SUM(total) OVER(
        PARTITION BY customer_id
        ORDER BY invoice_date, invoice_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_total

FROM invoice
ORDER BY
    customer_id,
    invoice_date,
    invoice_id;


/*
============================================================
7. RANKING FUNCTIONS
============================================================

Description:
Ranking functions assign positions to rows based on
specified values and ordering conditions.

ROW_NUMBER() : Assigns a unique sequential number.
RANK()       : Assigns ranks with gaps for tied values.
DENSE_RANK() : Assigns ranks without gaps for tied values.

Business Use:
Identify top customers, highest-value invoices,
and best-performing products.
*/


-- Practical 1: Compare all three ranking functions
-- Description: Ranks invoices by amount to demonstrate
-- differences between ROW_NUMBER, RANK, and DENSE_RANK.

SELECT
    invoice_id,
    customer_id,
    total,

    ROW_NUMBER() OVER(
        ORDER BY total DESC
    ) AS row_number,

    RANK() OVER(
        ORDER BY total DESC
    ) AS invoice_rank,

    DENSE_RANK() OVER(
        ORDER BY total DESC
    ) AS dense_rank

FROM invoice
ORDER BY total DESC;


/*
============================================================
8. DATE AND TIME FUNCTIONS
============================================================

Description:
Date and time functions help extract, format, compare,
and calculate date-related values.

Important Functions:

CURRENT_DATE     : Returns the current date.
CURRENT_TIMESTAMP: Returns the current date and time.
EXTRACT()        : Extracts year, month, day, etc.
DATE_TRUNC()     : Groups dates by a specified time unit.
TO_CHAR()        : Formats dates into readable text.
AGE()            : Calculates the difference between dates.
INTERVAL         : Adds or subtracts a time duration.

Business Use:
Analyze daily, monthly, and yearly revenue and track
business performance over time.
*/


-- Practical 1: Display invoice dates
-- Description: Displays all invoices with their transaction dates.

SELECT
    invoice_id,
    customer_id,
    invoice_date,
    total
FROM invoice
ORDER BY invoice_date;


-- Practical 2: Extract year, month and day
-- Description: Extracts individual date components from invoice dates.

SELECT
    invoice_id,
    invoice_date,

    EXTRACT(YEAR FROM invoice_date) AS invoice_year,
    EXTRACT(MONTH FROM invoice_date) AS invoice_month,
    EXTRACT(DAY FROM invoice_date) AS invoice_day

FROM invoice
ORDER BY invoice_date;


-- Practical 3: Calculate yearly revenue
-- Description: Groups invoices by year and calculates
-- total revenue and invoice count for each year.

SELECT
    EXTRACT(YEAR FROM invoice_date) AS revenue_year,
    SUM(total) AS yearly_revenue,
    COUNT(invoice_id) AS total_invoices

FROM invoice
GROUP BY EXTRACT(YEAR FROM invoice_date)
ORDER BY revenue_year;


-- Practical 4: Calculate monthly revenue
-- Description: Groups invoices by month and calculates
-- monthly revenue and total invoices.

SELECT
    DATE_TRUNC('month', invoice_date) AS revenue_month,
    SUM(total) AS monthly_revenue,
    COUNT(invoice_id) AS total_invoices

FROM invoice
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY revenue_month;


-- Practical 5: Format invoice dates using TO_CHAR()
-- Description: Converts invoice dates into readable
-- date, month-name, and year formats.

SELECT
    invoice_id,
    invoice_date,

    TO_CHAR(invoice_date, 'DD-MM-YYYY') AS formatted_date,
    TO_CHAR(invoice_date, 'Month') AS month_name,
    TO_CHAR(invoice_date, 'YYYY') AS year

FROM invoice;


-- Practical 6: Filter invoices between two dates
-- Description: Retrieves invoices belonging to calendar year 2020.

SELECT
    invoice_id,
    invoice_date,
    total

FROM invoice

WHERE invoice_date >= DATE '2020-01-01'
  AND invoice_date < DATE '2021-01-01'

ORDER BY invoice_date;


-- Practical 7: Find the latest invoice
-- Description: Retrieves the most recent invoice from the database.

SELECT
    invoice_id,
    customer_id,
    invoice_date,
    total

FROM invoice

ORDER BY invoice_date DESC, invoice_id DESC
LIMIT 1;


-- Practical 8: Calculate employee experience using AGE()
-- Description: Calculates the time difference between
-- employee hiring dates and the current date.

SELECT
    employee_id,
    first_name,
    last_name,
    hire_date,

    AGE(CURRENT_DATE, hire_date) AS experience_duration

FROM employee
ORDER BY hire_date;


-- Practical 9: Add and subtract dates using INTERVAL
-- Description: Calculates dates 30 days after and 10 days
-- before each invoice date.

SELECT
    invoice_id,
    invoice_date,

    invoice_date + INTERVAL '30 days' AS after_30_days,
    invoice_date - INTERVAL '10 days' AS before_10_days

FROM invoice;


-- Practical 10: Monthly revenue with running total
-- Description: Combines CTEs, DATE_TRUNC, and window
-- functions to calculate cumulative monthly revenue.

WITH monthly_revenue AS
(
    SELECT
        DATE_TRUNC('month', invoice_date) AS revenue_month,
        SUM(total) AS monthly_revenue
    FROM invoice
    GROUP BY DATE_TRUNC('month', invoice_date)
)

SELECT
    TO_CHAR(revenue_month, 'YYYY-MM') AS month,
    monthly_revenue,

    SUM(monthly_revenue) OVER(
        ORDER BY revenue_month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_revenue

FROM monthly_revenue
ORDER BY revenue_month;


/*
============================================================
9. FINAL DAY 3 PRACTICE CHALLENGE
============================================================

Business Problem:
The company wants to analyze monthly sales performance.

Requirements:
1. Display month and year.
2. Calculate total monthly revenue.
3. Count invoices per month.
4. Calculate average invoice amount per month.
5. Calculate running revenue across months.

Concepts Used:
CTE, DATE_TRUNC, SUM, COUNT, AVG, SUM() OVER().
*/


-- Final Practical: Monthly sales performance analysis

WITH monthly_sales AS
(
    SELECT
        DATE_TRUNC('month', invoice_date) AS revenue_month,
        SUM(total) AS monthly_revenue,
        COUNT(invoice_id) AS total_invoices,
        ROUND(AVG(total), 2) AS average_invoice_amount

    FROM invoice
    GROUP BY DATE_TRUNC('month', invoice_date)
)

SELECT
    TO_CHAR(revenue_month, 'YYYY-MM') AS month_year,
    monthly_revenue,
    total_invoices,
    average_invoice_amount,

    SUM(monthly_revenue) OVER(
        ORDER BY revenue_month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_revenue

FROM monthly_sales
ORDER BY revenue_month;


/*
============================================================
              DAY 3 - COMPLETION CHECKLIST
============================================================

[ ] Database Inspection
[ ] INNER JOIN
[ ] LEFT JOIN
[ ] Subqueries
[ ] CTEs
[ ] CASE WHEN
[ ] Window Functions
[ ] Ranking Functions
[ ] Date and Time Functions
[ ] Final Monthly Sales Challenge
[ ] Save SQL File
[ ] Capture GitHub Screenshots

File Name:
Day_3_Advanced_SQL.sql

============================================================
                  END OF DAY 3
============================================================
*/
