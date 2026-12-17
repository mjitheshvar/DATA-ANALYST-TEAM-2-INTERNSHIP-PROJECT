

-- =====================================================
-- PROJECT: E-COMMERCE DELIVERY & LOGISTICS PERFORMANCE
-- SQL IMPLEMENTATION
-- DATABASE: ecommerce_logistics_db
-- TABLE: dataco_cleaned_analysis
-- =====================================================


-- =====================================================
-- SECTION 1: BASIC SQL QUERIES
-- =====================================================


-- Query 1: Display all columns and first 10 records
SELECT *
FROM public.dataco_cleaned_analysis
LIMIT 10;


-- Query 2: Display total number of records
SELECT COUNT(*) AS total_records
FROM public.dataco_cleaned_analysis;


-- Query 3: Display selected product details
SELECT
    "Product Name",
    "Category Name",
    "Product Price",
    "Sales"
FROM public.dataco_cleaned_analysis
LIMIT 20;


-- Query 4: Display unique product categories
SELECT DISTINCT "Category Name"
FROM public.dataco_cleaned_analysis;


-- Query 5: Display unique shipping modes
SELECT DISTINCT "Shipping Mode"
FROM public.dataco_cleaned_analysis;


-- Query 6: Display unique markets
SELECT DISTINCT "Market"
FROM public.dataco_cleaned_analysis;


-- Query 7: Display top 10 products based on sales
SELECT
    "Product Name",
    "Sales"
FROM public.dataco_cleaned_analysis
ORDER BY "Sales" DESC
LIMIT 10;


-- Query 8: Display lowest 10 sales records
SELECT
    "Product Name",
    "Sales"
FROM public.dataco_cleaned_analysis
ORDER BY "Sales" ASC
LIMIT 10;


-- Query 9: Display order details
SELECT
    "Order Status",
    "Order City",
    "Order Country",
    "Shipping Mode"
FROM public.dataco_cleaned_analysis
LIMIT 20;


-- Query 10: Display customer details
SELECT
    "Customer City",
    "Customer Country",
    "Customer Segment"
FROM public.dataco_cleaned_analysis
LIMIT 20;


-- END OF SECTION 1



-- =====================================================
-- SECTION 2: FILTERING QUERIES
-- =====================================================


-- Query 11: Find records with late delivery risk
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Late_delivery_risk" = 1
LIMIT 20;


-- Query 12: Find orders with Standard Class shipping
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Shipping Mode" = 'Standard Class'
LIMIT 20;


-- Query 13: Find orders from the Europe market
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Market" = 'Europe'
LIMIT 20;


-- Query 14: Find records where sales are greater than 500
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Sales" > 500
LIMIT 20;


-- Query 15: Find cancelled orders
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Order Status" = 'CANCELED'
LIMIT 20;


-- Query 16: Find orders with sales between 100 and 500
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Sales" BETWEEN 100 AND 500
LIMIT 20;


-- Query 17: Find orders from India or the United States
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Order Country" IN ('India', 'United States')
LIMIT 20;


-- Query 18: Find records with high sales and late delivery risk
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Sales" > 500
AND "Late_delivery_risk" = 1
LIMIT 20;


-- Query 19: Find products whose names contain 'Nike'
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Product Name" ILIKE '%Nike%'
LIMIT 20;


-- Query 20: Find orders that are not cancelled
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Order Status" <> 'CANCELED'
LIMIT 20;


-- END OF SECTION 2



-- =====================================================
-- SECTION 3: AGGREGATION QUERIES
-- =====================================================


-- Query 21: Count total records
SELECT COUNT(*) AS total_records
FROM public.dataco_cleaned_analysis;


-- Query 22: Calculate total sales
SELECT SUM("Sales") AS total_sales
FROM public.dataco_cleaned_analysis;


-- Query 23: Calculate total profit
SELECT SUM("Order Profit Per Order") AS total_profit
FROM public.dataco_cleaned_analysis;


-- Query 24: Calculate average sales
SELECT ROUND(AVG("Sales"), 2) AS average_sales
FROM public.dataco_cleaned_analysis;


-- Query 25: Find maximum sales
SELECT MAX("Sales") AS maximum_sales
FROM public.dataco_cleaned_analysis;


-- Query 26: Find minimum sales
SELECT MIN("Sales") AS minimum_sales
FROM public.dataco_cleaned_analysis;


-- Query 27: Calculate average delivery days
SELECT ROUND(AVG("Actual_Shipping_Days"), 2) AS average_delivery_days
FROM public.dataco_cleaned_analysis;


-- Query 28: Count records by delivery status
SELECT
    "Delivery Status",
    COUNT(*) AS total_records
FROM public.dataco_cleaned_analysis
GROUP BY "Delivery Status"
ORDER BY total_records DESC;


-- Query 29: Calculate total sales by market
SELECT
    "Market",
    SUM("Sales") AS total_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Market"
ORDER BY total_sales DESC;


-- Query 30: Calculate total profit by product category
SELECT
    "Category Name",
    SUM("Order Profit Per Order") AS total_profit
FROM public.dataco_cleaned_analysis
GROUP BY "Category Name"
ORDER BY total_profit DESC;


-- Query 31: Calculate sales by shipping mode
SELECT
    "Shipping Mode",
    SUM("Sales") AS total_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Shipping Mode"
ORDER BY total_sales DESC;


-- Query 32: Calculate average delivery days by shipping mode
SELECT
    "Shipping Mode",
    ROUND(AVG("Actual_Shipping_Days"), 2) AS average_delivery_days
FROM public.dataco_cleaned_analysis
GROUP BY "Shipping Mode"
ORDER BY average_delivery_days;


-- END OF SECTION 3



-- ==========================================
-- SECTION 4: JOIN QUERIES
-- ==========================================

-- QUERY 33: Join Market Sales and Late Delivery Risk

WITH market_sales AS (
    SELECT
        "Market",
        SUM("Sales") AS total_sales
    FROM public.dataco_cleaned_analysis
    GROUP BY "Market"
),
market_risk AS (
    SELECT
        "Market",
        COUNT(*) AS total_records,
        COUNT(*) FILTER (
            WHERE "Late_delivery_risk" = 1
        ) AS late_risk_records
    FROM public.dataco_cleaned_analysis
    GROUP BY "Market"
)
SELECT
    ms."Market",
    ms.total_sales,
    mr.total_records,
    mr.late_risk_records
FROM market_sales ms
INNER JOIN market_risk mr
    ON ms."Market" = mr."Market";


-- QUERY 34: Join Category Sales and Category Profit

WITH category_sales AS (
    SELECT
        "Category Name",
        SUM("Sales") AS total_sales
    FROM public.dataco_cleaned_analysis
    GROUP BY "Category Name"
),
category_profit AS (
    SELECT
        "Category Name",
        SUM("Order Profit Per Order") AS total_profit
    FROM public.dataco_cleaned_analysis
    GROUP BY "Category Name"
)
SELECT
    cs."Category Name",
    cs.total_sales,
    cp.total_profit
FROM category_sales cs
INNER JOIN category_profit cp
    ON cs."Category Name" = cp."Category Name";


-- QUERY 35: Join Shipping Mode and Delivery Performance

WITH shipping_records AS (
    SELECT
        "Shipping Mode",
        COUNT(*) AS total_records
    FROM public.dataco_cleaned_analysis
    GROUP BY "Shipping Mode"
),
shipping_days AS (
    SELECT
        "Shipping Mode",
        AVG("Actual_Shipping_Days") AS avg_shipping_days
    FROM public.dataco_cleaned_analysis
    GROUP BY "Shipping Mode"
)
SELECT
    sr."Shipping Mode",
    sr.total_records,
    sd.avg_shipping_days
FROM shipping_records sr
INNER JOIN shipping_days sd
    ON sr."Shipping Mode" = sd."Shipping Mode";


-- QUERY 36: Join Country Sales and Country Records

WITH country_sales AS (
    SELECT
        "Order Country",
        SUM("Sales") AS total_sales
    FROM public.dataco_cleaned_analysis
    GROUP BY "Order Country"
),
country_records AS (
    SELECT
        "Order Country",
        COUNT(*) AS total_records
    FROM public.dataco_cleaned_analysis
    GROUP BY "Order Country"
)
SELECT
    cs."Order Country",
    cs.total_sales,
    cr.total_records
FROM country_sales cs
INNER JOIN country_records cr
    ON cs."Order Country" = cr."Order Country";
