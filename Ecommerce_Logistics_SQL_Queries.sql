-- ============================================================================
-- PROJECT : E-Commerce Delivery & Logistics Performance Analysis
-- MODULE  : SQL Implementation (PostgreSQL Compatible)
-- BRANCH  : MAYURI-MANGADE
-- DATABASE: ecommerce_logistics_db
-- TABLE   : public.dataco_cleaned_analysis
-- SOURCE  : Hiral-Patel/DataCo_Cleaned_Analysis_Public.csv
--           (rebuilt from canonical DataCoSupplyChainDataset.csv, 8gx2fvg2k6-5.zip)
--           Expected rows: 180,519 order-item rows | 65,752 unique orders
--           Eligible non-cancelled rows: 172,765  | 62,897 unique orders
--
-- IMPORTANT ANALYTICAL DEFINITIONS:
--   1. Table grain = order-item line (180,519 rows across 65,752 unique "Order Id").
--   2. "Days for shipping (real)" = actual shipping duration (0–6 days).
--   3. "Days for shipment (scheduled)" = scheduled shipping duration (0–4 days).
--   4. "Shipping_Delay_Days" = real - scheduled.
--   5. Actual late delivery is derived from "Shipping_Delay_Days" > 0 on eligible
--      non-cancelled records ("Delivery Status" <> 'Shipping canceled').
--   6. "Late_delivery_risk" is a risk indicator, NOT proof of actual late delivery.
--   7. "Shipping Mode" is a service tier, NOT a carrier identifier.
--   8. "shipping date (DateOrders)" is the SHIPMENT timestamp, NOT customer delivery.
--   9. "Order Profit Per Order" == "Benefit per order" and varies across items in
--      45,902 multi-item orders — it behaves as an ORDER-ITEM-level metric, so
--      SUM("Order Profit Per Order") across rows does NOT double-count.
--  10. "Delivery Status" = 'Shipping canceled' combines BOTH
--      "Order Status" = 'CANCELED' (3,692 rows / 1,367 orders) AND
--      "Order Status" = 'SUSPECTED_FRAUD' (4,062 rows / 1,488 orders).
--  11. Distance analysis is NOT performed because verified fulfillment origin
--      coordinates are unavailable in the dataset (Latitude/Longitude are
--      unverified customer-area coordinates and excluded from the public CSV).
--  12. Statistical results reflect observed associations, not causal claims.
--
-- POSTGRESQL NOTE:
--   * AVG(...) on DOUBLE PRECISION columns is cast to ::numeric before ROUND(..., 2)
--     so queries execute cleanly in PostgreSQL without type-mismatch errors.
--   * These updated queries were statically validated against the cleaned CSV
--     schema and cross-checked with equivalent SQLite/Python logic where noted;
--     no PostgreSQL server was connected in the audit environment. Execute in
--     PostgreSQL after loading the canonical 180,519-row CSV.
-- ============================================================================


-- ============================================================================
-- SECTION 1: BASIC EXPLORATION QUERIES (Q01–Q10)
-- ============================================================================

-- Q01: Preview 10 records (non-PII analysis table)
SELECT *
FROM public.dataco_cleaned_analysis
LIMIT 10;

-- Q02: Row count vs. unique orders vs. unique order-item lines
SELECT
    COUNT(*) AS total_order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    COUNT(DISTINCT "Order Item Id") AS unique_order_item_ids,
    ROUND((COUNT(*)::numeric / NULLIF(COUNT(DISTINCT "Order Id"), 0)), 2) AS avg_items_per_order
FROM public.dataco_cleaned_analysis;

-- Q03: Selected product pricing and sales columns (sample)
SELECT
    "Product Name",
    "Category Name",
    "Department Name",
    "Product Price",
    "Order Item Quantity",
    "Sales",
    "Order Item Total"
FROM public.dataco_cleaned_analysis
LIMIT 20;

-- Q04: Distinct product categories
SELECT DISTINCT "Category Name"
FROM public.dataco_cleaned_analysis
ORDER BY "Category Name";

-- Q05: Distinct shipping modes (service tiers — NOT carriers)
SELECT DISTINCT "Shipping Mode"
FROM public.dataco_cleaned_analysis
ORDER BY "Shipping Mode";

-- Q06: Distinct markets and order regions
SELECT DISTINCT "Market", "Order Region"
FROM public.dataco_cleaned_analysis
ORDER BY "Market", "Order Region";

-- Q07: Top 10 products by TOTAL gross sales (CORRECTED: grouped & summed)
SELECT
    "Product Name",
    COUNT(*) AS order_item_rows,
    SUM("Order Item Quantity") AS total_units_sold,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Item Total")::numeric, 2) AS total_net_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Product Name"
ORDER BY total_gross_sales DESC
LIMIT 10;

-- Q08: Bottom 10 products by TOTAL gross sales (grouped & summed)
SELECT
    "Product Name",
    COUNT(*) AS order_item_rows,
    SUM("Order Item Quantity") AS total_units_sold,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Product Name"
ORDER BY total_gross_sales ASC
LIMIT 10;

-- Q09: Order status and destination geography sample
SELECT
    "Order Id",
    "Order Status",
    "Delivery Status",
    "Order City",
    "Order Country",
    "Order Region",
    "Shipping Mode"
FROM public.dataco_cleaned_analysis
LIMIT 20;

-- Q10: Date range and data-quality validation flags check
SELECT
    MIN("order date (DateOrders)") AS min_order_date,
    MAX("order date (DateOrders)") AS max_order_date,
    MIN("shipping date (DateOrders)") AS min_shipping_date,
    MAX("shipping date (DateOrders)") AS max_shipping_date,
    COUNT(*) FILTER (WHERE "Invalid_Date_Sequence" = TRUE) AS invalid_date_sequence_rows,
    COUNT(*) FILTER (WHERE "Structural_Data_Issue" = TRUE) AS structural_issue_rows,
    COUNT(*) FILTER (WHERE "Customer_Zip_Shifted_Flag" = TRUE) AS customer_zip_shifted_rows
FROM public.dataco_cleaned_analysis;


-- ============================================================================
-- SECTION 2: FILTERING QUERIES (Q11–Q20)
-- ============================================================================

-- Q11: Records flagged with Late_delivery_risk = 1 (RISK INDICATOR ONLY)
SELECT
    "Order Id",
    "Order Item Id",
    "Delivery Status",
    "Days for shipping (real)",
    "Days for shipment (scheduled)",
    "Shipping_Delay_Days",
    "Late_delivery_risk"
FROM public.dataco_cleaned_analysis
WHERE "Late_delivery_risk" = 1
LIMIT 20;

-- Q12: Records with ACTUAL late delivery (eligible non-cancelled & delay > 0)
SELECT
    "Order Id",
    "Order Item Id",
    "Shipping Mode",
    "Order Region",
    "Days for shipping (real)",
    "Days for shipment (scheduled)",
    "Shipping_Delay_Days",
    "Calculated_Delivery_Status"
FROM public.dataco_cleaned_analysis
WHERE "Delivery Status" <> 'Shipping canceled'
  AND "Shipping_Delay_Days" > 0
LIMIT 20;

-- Q13: Records using Standard Class shipping mode (service tier, not carrier)
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Shipping Mode" = 'Standard Class'
LIMIT 20;

-- Q14: Records from the Europe market
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Market" = 'Europe'
LIMIT 20;

-- Q15: High-value order-item lines (gross sales > 500)
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Sales" > 500
LIMIT 20;

-- Q16: Order-item lines with Order Status = 'CANCELED' only
-- (See Section 5 for comparison against 'SUSPECTED_FRAUD' and 'Shipping canceled')
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Order Status" = 'CANCELED'
LIMIT 20;

-- Q17: Order-item lines with gross sales between 100 and 500
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Sales" BETWEEN 100 AND 500
LIMIT 20;

-- Q18: Orders shipped to India or United States (NOTE: CSV uses Spanish 'Estados Unidos')
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Order Country" IN ('India', 'Estados Unidos', 'United States')
LIMIT 20;

-- Q19: Products containing 'Nike' (case-insensitive PostgreSQL ILIKE)
SELECT DISTINCT "Product Name", "Category Name", "Product Price"
FROM public.dataco_cleaned_analysis
WHERE "Product Name" ILIKE '%Nike%'
ORDER BY "Product Name";

-- Q20: Eligible non-cancelled records (excludes BOTH CANCELED and SUSPECTED_FRAUD)
SELECT *
FROM public.dataco_cleaned_analysis
WHERE "Delivery Status" <> 'Shipping canceled'
LIMIT 20;


-- ============================================================================
-- SECTION 3: AGGREGATION QUERIES (Q21–Q30)
-- ============================================================================

-- Q21: Verify profit/sales column grain (confirms item-level profit — no double counting)
WITH order_profit_spread AS (
    SELECT
        "Order Id",
        COUNT(DISTINCT "Order Profit Per Order") AS distinct_profit_values,
        COUNT(DISTINCT "Benefit per order") AS distinct_benefit_values,
        COUNT(*) AS line_items
    FROM public.dataco_cleaned_analysis
    GROUP BY "Order Id"
)
SELECT
    COUNT(*) AS total_unique_orders,
    COUNT(*) FILTER (WHERE line_items > 1) AS multi_item_orders,
    COUNT(*) FILTER (WHERE distinct_profit_values > 1) AS orders_with_varying_item_profit,
    COUNT(*) FILTER (WHERE distinct_benefit_values > 1) AS orders_with_varying_benefit
FROM order_profit_spread;

-- Q22: Overall gross sales, net sales, discount, and order-item profit (all rows)
SELECT
    COUNT(*) AS total_order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Item Discount")::numeric, 2) AS total_discounts,
    ROUND(SUM("Order Item Total")::numeric, 2) AS total_net_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit,
    COUNT(*) FILTER (WHERE "Order Profit Per Order" < 0) AS loss_making_rows
FROM public.dataco_cleaned_analysis;

-- Q23: Summary statistics for line-item gross sales
SELECT
    ROUND(AVG("Sales")::numeric, 2) AS avg_line_sales,
    ROUND(MIN("Sales")::numeric, 2) AS min_line_sales,
    ROUND(MAX("Sales")::numeric, 2) AS max_line_sales
FROM public.dataco_cleaned_analysis;

-- Q24: Average actual & scheduled shipping days (ELIGIBLE NON-CANCELLED ONLY)
SELECT
    COUNT(*) AS eligible_non_cancelled_rows,
    ROUND(AVG("Actual_Shipping_Days")::numeric, 2) AS avg_actual_shipping_days,
    ROUND(AVG("Days for shipment (scheduled)")::numeric, 2) AS avg_scheduled_shipping_days,
    ROUND(AVG("Shipping_Delay_Days")::numeric, 2) AS avg_shipping_delay_days
FROM public.dataco_cleaned_analysis
WHERE "Delivery Status" <> 'Shipping canceled'
  AND "Days for shipping (real)" IS NOT NULL
  AND "Days for shipment (scheduled)" IS NOT NULL;

-- Q25: Record and unique-order counts by recorded Delivery Status
SELECT
    "Delivery Status",
    COUNT(*) AS order_item_rows,
    ROUND(COUNT(*)::numeric * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_all_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(
        COUNT(DISTINCT "Order Id")::numeric * 100.0
        / SUM(COUNT(DISTINCT "Order Id")) OVER (),
        2
    ) AS pct_of_all_orders
FROM public.dataco_cleaned_analysis
GROUP BY "Delivery Status"
ORDER BY order_item_rows DESC;

-- Q26: Gross sales, net sales, and profit by Market
SELECT
    "Market",
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Item Total")::numeric, 2) AS total_net_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
FROM public.dataco_cleaned_analysis
GROUP BY "Market"
ORDER BY total_gross_sales DESC;

-- Q27: Gross sales and item-level profit by Product Category
SELECT
    "Category Name",
    COUNT(*) AS order_item_rows,
    SUM("Order Item Quantity") AS total_units_sold,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
FROM public.dataco_cleaned_analysis
GROUP BY "Category Name"
ORDER BY total_item_profit DESC;

-- Q28: Sales by Customer Segment
SELECT
    "Customer Segment",
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
FROM public.dataco_cleaned_analysis
GROUP BY "Customer Segment"
ORDER BY total_gross_sales DESC;

-- Q29: Sales by Payment Type
SELECT
    "Type" AS payment_type,
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Type"
ORDER BY total_gross_sales DESC;

-- Q30: Gross sales distribution by year and month
SELECT
    SUBSTRING("order date (DateOrders)"::text FROM 1 FOR 7) AS order_year_month,
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
FROM public.dataco_cleaned_analysis
GROUP BY order_year_month
ORDER BY order_year_month;


-- ============================================================================
-- SECTION 4: DELIVERY PERFORMANCE ANALYSIS (Q31–Q34)
-- (Strictly separates ACTUAL late delivery from Late_delivery_risk indicator;
--  denominator = eligible non-cancelled records with valid shipping measures)
-- ============================================================================

-- Q31: Actual delivery outcomes derived from Shipping_Delay_Days (order-item rows)
WITH eligible AS (
    SELECT *
    FROM public.dataco_cleaned_analysis
    WHERE "Delivery Status" <> 'Shipping canceled'
      AND "Days for shipping (real)" IS NOT NULL
      AND "Days for shipment (scheduled)" IS NOT NULL
)
SELECT
    COUNT(*) AS eligible_rows,
    COUNT(*) FILTER (WHERE "Shipping_Delay_Days" > 0) AS actual_late_rows,
    COUNT(*) FILTER (WHERE "Shipping_Delay_Days" = 0) AS on_time_rows,
    COUNT(*) FILTER (WHERE "Shipping_Delay_Days" < 0) AS advance_rows,
    ROUND(COUNT(*) FILTER (WHERE "Shipping_Delay_Days" > 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS actual_late_rate_pct,
    ROUND(COUNT(*) FILTER (WHERE "Shipping_Delay_Days" = 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS on_time_rate_pct,
    ROUND(COUNT(*) FILTER (WHERE "Shipping_Delay_Days" < 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS advance_rate_pct,
    ROUND(AVG("Actual_Shipping_Days")::numeric, 2) AS avg_actual_days,
    ROUND(AVG("Days for shipment (scheduled)")::numeric, 2) AS avg_scheduled_days,
    ROUND(AVG("Shipping_Delay_Days")::numeric, 2) AS avg_delay_days
FROM eligible;

-- Q32: Actual delivery outcomes at UNIQUE-ORDER grain (deduplicated by Order Id)
WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Delivery Status") AS delivery_status,
        MAX("Actual_Shipping_Days") AS actual_days,
        MAX("Days for shipment (scheduled)") AS scheduled_days,
        MAX("Shipping_Delay_Days") AS delay_days
    FROM public.dataco_cleaned_analysis
    GROUP BY "Order Id"
),
eligible_orders AS (
    SELECT *
    FROM order_level
    WHERE delivery_status <> 'Shipping canceled'
      AND actual_days IS NOT NULL
      AND scheduled_days IS NOT NULL
)
SELECT
    COUNT(*) AS eligible_unique_orders,
    COUNT(*) FILTER (WHERE delay_days > 0) AS actual_late_orders,
    COUNT(*) FILTER (WHERE delay_days = 0) AS on_time_orders,
    COUNT(*) FILTER (WHERE delay_days < 0) AS advance_orders,
    ROUND(COUNT(*) FILTER (WHERE delay_days > 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS actual_late_rate_pct,
    ROUND(COUNT(*) FILTER (WHERE delay_days = 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS on_time_rate_pct,
    ROUND(COUNT(*) FILTER (WHERE delay_days < 0)::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS advance_rate_pct
FROM eligible_orders;

-- Q33: Reconcile Late_delivery_risk (risk flag) vs. Calculated_Delivery_Status (actual)
SELECT
    "Calculated_Delivery_Status",
    "Late_delivery_risk",
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders
FROM public.dataco_cleaned_analysis
GROUP BY "Calculated_Delivery_Status", "Late_delivery_risk"
ORDER BY "Calculated_Delivery_Status", "Late_delivery_risk";

-- Q34: Shipping_Delay_Days distribution (eligible non-cancelled rows)
SELECT
    "Shipping_Delay_Days",
    COUNT(*) AS order_item_rows,
    ROUND(COUNT(*)::numeric * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_eligible_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders
FROM public.dataco_cleaned_analysis
WHERE "Delivery Status" <> 'Shipping canceled'
GROUP BY "Shipping_Delay_Days"
ORDER BY "Shipping_Delay_Days";


-- ============================================================================
-- SECTION 5: ORDER CANCELLATION ANALYSIS (Q35–Q36)
-- (Denominator = ALL records / ALL unique orders)
-- ============================================================================

-- Q35: Order Status vs. Delivery Status breakdown (CANCELED vs SUSPECTED_FRAUD)
SELECT
    "Order Status",
    "Delivery Status",
    COUNT(*) AS order_item_rows,
    ROUND(COUNT(*)::numeric * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_all_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    ROUND(
        COUNT(DISTINCT "Order Id")::numeric * 100.0
        / SUM(COUNT(DISTINCT "Order Id")) OVER (),
        2
    ) AS pct_of_all_orders
FROM public.dataco_cleaned_analysis
GROUP BY "Order Status", "Delivery Status"
ORDER BY order_item_rows DESC;

-- Q36: Cancellation rates summary (explicitly distinguishing definitions)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT "Order Id") AS total_unique_orders,
    COUNT(*) FILTER (WHERE "Order Status" = 'CANCELED') AS canceled_only_rows,
    ROUND(COUNT(*) FILTER (WHERE "Order Status" = 'CANCELED')::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS canceled_only_row_pct,
    COUNT(*) FILTER (WHERE "Order Status" = 'SUSPECTED_FRAUD') AS suspected_fraud_rows,
    ROUND(COUNT(*) FILTER (WHERE "Order Status" = 'SUSPECTED_FRAUD')::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS suspected_fraud_row_pct,
    COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled') AS shipping_canceled_rows,
    ROUND(COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS shipping_canceled_row_pct,
    COUNT(DISTINCT "Order Id") FILTER (WHERE "Delivery Status" = 'Shipping canceled') AS shipping_canceled_orders,
    ROUND(
        COUNT(DISTINCT "Order Id") FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0
        / NULLIF(COUNT(DISTINCT "Order Id"), 0),
        2
    ) AS shipping_canceled_order_pct
FROM public.dataco_cleaned_analysis;


-- ============================================================================
-- SECTION 6: REGIONAL DELIVERY PERFORMANCE (Q37–Q39)
-- ============================================================================

-- Q37: Market-level delivery performance & cancellation rate
SELECT
    "Market",
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled') AS canceled_rows,
    ROUND(COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS cancellation_rate_pct,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0) AS actual_late_rows,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days
FROM public.dataco_cleaned_analysis
GROUP BY "Market"
ORDER BY actual_late_rate_pct DESC;

-- Q38: Region-level delivery performance (all 23 regions, trimmed in cleaned CSV)
SELECT
    "Market",
    "Order Region",
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days
FROM public.dataco_cleaned_analysis
GROUP BY "Market", "Order Region"
ORDER BY actual_late_rate_pct DESC, eligible_rows DESC;

-- Q39: Top 15 destination countries by eligible volume with actual late rate
SELECT
    "Order Country",
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days
FROM public.dataco_cleaned_analysis
GROUP BY "Order Country"
ORDER BY eligible_rows DESC
LIMIT 15;


-- ============================================================================
-- SECTION 7: SHIPPING-MODE ANALYSIS (Q40)
-- NOTE: Shipping Mode is a service tier, NOT a carrier identifier.
-- ============================================================================

-- Q40: Delivery performance by Shipping Mode (eligible non-cancelled rows for KPIs)
SELECT
    "Shipping Mode",
    COUNT(*) AS total_rows,
    COUNT(DISTINCT "Order Id") AS total_unique_orders,
    COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled') AS canceled_rows,
    ROUND(COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0 / NULLIF(COUNT(*), 0), 2) AS cancellation_rate_pct,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days,
    ROUND(AVG("Days for shipment (scheduled)") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_scheduled_days,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales
FROM public.dataco_cleaned_analysis
GROUP BY "Shipping Mode"
ORDER BY actual_late_rate_pct DESC;


-- ============================================================================
-- SECTION 8: WEEKDAY ANALYSIS (Q41)
-- ============================================================================

-- Q41: Order volume, cancellation rate, and actual late rate by Order Weekday
SELECT
    "Order_Weekday",
    COUNT(*) AS total_rows,
    COUNT(DISTINCT "Order Id") AS unique_orders,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days
FROM public.dataco_cleaned_analysis
GROUP BY "Order_Weekday"
ORDER BY CASE "Order_Weekday"
    WHEN 'Monday'    THEN 1
    WHEN 'Tuesday'   THEN 2
    WHEN 'Wednesday' THEN 3
    WHEN 'Thursday'  THEN 4
    WHEN 'Friday'    THEN 5
    WHEN 'Saturday'  THEN 6
    WHEN 'Sunday'    THEN 7
    ELSE 8
END;


-- ============================================================================
-- SECTION 9: PRODUCT-CATEGORY & DEPARTMENT ANALYSIS (Q42–Q43)
-- ============================================================================

-- Q42: Category-level sales, profit, and actual delivery performance
SELECT
    "Category Name",
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled')::numeric * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days
FROM public.dataco_cleaned_analysis
GROUP BY "Category Name"
ORDER BY eligible_rows DESC;

-- Q43: Department-level delivery performance & profitability
SELECT
    "Department Name",
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
    ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct
FROM public.dataco_cleaned_analysis
GROUP BY "Department Name"
ORDER BY total_gross_sales DESC;


-- ============================================================================
-- SECTION 10: ADVANCED QUERIES, CTEs & EXECUTIVE KPI SUMMARY (Q44–Q47)
-- (Includes previously missing KPI Summary section referenced in README)
-- ============================================================================

-- Q44: Market sales joined with actual late delivery vs. risk flag counts (CTE + JOIN)
WITH market_financials AS (
    SELECT
        "Market",
        COUNT(*) AS total_rows,
        COUNT(DISTINCT "Order Id") AS unique_orders,
        ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
        ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
    FROM public.dataco_cleaned_analysis
    GROUP BY "Market"
),
market_delivery AS (
    SELECT
        "Market",
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0) AS actual_late_rows,
        COUNT(*) FILTER (WHERE "Late_delivery_risk" = 1) AS risk_flagged_rows
    FROM public.dataco_cleaned_analysis
    GROUP BY "Market"
)
SELECT
    mf."Market",
    mf.total_rows,
    mf.unique_orders,
    mf.total_gross_sales,
    mf.total_item_profit,
    md.eligible_rows,
    md.actual_late_rows,
    md.risk_flagged_rows,
    ROUND(md.actual_late_rows::numeric * 100.0 / NULLIF(md.eligible_rows, 0), 2) AS actual_late_rate_pct
FROM market_financials mf
INNER JOIN market_delivery md
    ON mf."Market" = md."Market"
ORDER BY actual_late_rate_pct DESC;

-- Q45: Rank Order Regions within each Market by actual late delivery rate (Window function)
WITH region_stats AS (
    SELECT
        "Market",
        "Order Region",
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
        ROUND(
            COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
            / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
            2
        ) AS actual_late_rate_pct
    FROM public.dataco_cleaned_analysis
    GROUP BY "Market", "Order Region"
)
SELECT
    "Market",
    "Order Region",
    eligible_rows,
    actual_late_rate_pct,
    RANK() OVER (PARTITION BY "Market" ORDER BY actual_late_rate_pct DESC) AS late_rate_rank_in_market
FROM region_stats
ORDER BY "Market", late_rate_rank_in_market;

-- Q46: Shipping Mode x Market actual late rate matrix (CTE cross-tab)
SELECT
    "Shipping Mode",
    "Market",
    COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
    ROUND(
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0)::numeric * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled'), 0),
        2
    ) AS actual_late_rate_pct,
    ROUND(AVG("Shipping_Delay_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_delay_days
FROM public.dataco_cleaned_analysis
GROUP BY "Shipping Mode", "Market"
ORDER BY "Shipping Mode", actual_late_rate_pct DESC;

-- Q47: Executive KPI Summary (order-item grain & unique-order grain side by side)
WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Order Status") AS order_status,
        MAX("Delivery Status") AS delivery_status,
        MAX("Shipping_Delay_Days") AS delay_days,
        MAX("Actual_Shipping_Days") AS actual_days,
        MAX("Days for shipment (scheduled)") AS scheduled_days
    FROM public.dataco_cleaned_analysis
    GROUP BY "Order Id"
),
item_kpis AS (
    SELECT
        COUNT(*) AS total_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" = 'Shipping canceled') AS canceled_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled') AS eligible_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" > 0) AS actual_late_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" = 0) AS on_time_rows,
        COUNT(*) FILTER (WHERE "Delivery Status" <> 'Shipping canceled' AND "Shipping_Delay_Days" < 0) AS advance_rows,
        ROUND(AVG("Actual_Shipping_Days") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_actual_days,
        ROUND(AVG("Days for shipment (scheduled)") FILTER (WHERE "Delivery Status" <> 'Shipping canceled')::numeric, 2) AS avg_scheduled_days,
        ROUND(SUM("Sales")::numeric, 2) AS total_gross_sales,
        ROUND(SUM("Order Item Total")::numeric, 2) AS total_net_sales,
        ROUND(SUM("Order Profit Per Order")::numeric, 2) AS total_item_profit
    FROM public.dataco_cleaned_analysis
),
order_kpis AS (
    SELECT
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE delivery_status = 'Shipping canceled') AS canceled_orders,
        COUNT(*) FILTER (WHERE delivery_status <> 'Shipping canceled') AS eligible_orders,
        COUNT(*) FILTER (WHERE delivery_status <> 'Shipping canceled' AND delay_days > 0) AS actual_late_orders
    FROM order_level
)
SELECT
    ik.total_rows,
    ok.total_orders,
    ik.eligible_rows,
    ok.eligible_orders,
    ik.canceled_rows,
    ok.canceled_orders,
    ROUND(ik.canceled_rows::numeric * 100.0 / NULLIF(ik.total_rows, 0), 2) AS cancellation_rate_row_pct,
    ROUND(ok.canceled_orders::numeric * 100.0 / NULLIF(ok.total_orders, 0), 2) AS cancellation_rate_order_pct,
    ROUND(ik.actual_late_rows::numeric * 100.0 / NULLIF(ik.eligible_rows, 0), 2) AS actual_late_rate_row_pct,
    ROUND(ok.actual_late_orders::numeric * 100.0 / NULLIF(ok.eligible_orders, 0), 2) AS actual_late_rate_order_pct,
    ROUND(ik.on_time_rows::numeric * 100.0 / NULLIF(ik.eligible_rows, 0), 2) AS on_time_rate_row_pct,
    ROUND(ik.advance_rows::numeric * 100.0 / NULLIF(ik.eligible_rows, 0), 2) AS advance_rate_row_pct,
    ik.avg_actual_days,
    ik.avg_scheduled_days,
    ik.total_gross_sales,
    ik.total_net_sales,
    ik.total_item_profit
FROM item_kpis ik
CROSS JOIN order_kpis ok;

-- ============================================================================
-- DISTANCE & CARRIER FEASIBILITY NOTE:
--   * Distance analysis: NOT implemented. The raw dataset lacks destination
--     coordinates and verified origin/warehouse coordinates (Latitude/Longitude
--     contain 11,835 customer-area pairs in PR/US, not store/hub locations).
--   * Carrier analysis: NOT implemented. No carrier identifier exists in the
--     dataset; "Shipping Mode" represents service tier only.
-- ============================================================================
