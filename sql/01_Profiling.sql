/* ============================================================================
   File:         01_Profiling.sql
   Source Table: [OpenData].[ECommerceDeliveryShippingData2026]
   Author:       Ambrosia Ardenvale-Wood
   Created:      12/01/2026
   Updated:      12/02/2026 (added weather_condition, delivery_status,
                 delivery_attempts; added logic-consistency checks 7-9;
                 replaced GETDATE() with fixed 2026-12-01 cutoff)
   Purpose:      Step 1 data profiling for Week 10 Final Project (Part 1).
                 Profiles every source column used by
                 Analytics.vw_FulfillmentOperations (20 columns).
                 Findings and cleaning decisions are summarized in the
                 comment block at the bottom of this file.
   ============================================================================ */

-- 1. Total row count
SELECT COUNT(*) AS total_rows
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 2. Date range & suspicious dates check (order_date)
--    Fixed cutoff of 2026-12-01 (project start date) is used instead of
--    GETDATE() so results are repeatable on any day the file is rerun.
SELECT
    MIN(order_date) AS raw_min_order_date,
    MAX(order_date) AS raw_max_order_date,
    MIN(TRY_CONVERT(DATE, order_date)) AS parsed_min_order_date,
    MAX(TRY_CONVERT(DATE, order_date)) AS parsed_max_order_date,
    SUM(CASE WHEN order_date IS NOT NULL AND TRY_CONVERT(DATE, order_date) IS NULL THEN 1 ELSE 0 END) AS failed_date_conversions,
    SUM(CASE WHEN TRY_CONVERT(DATE, order_date) < '2026-01-01' OR TRY_CONVERT(DATE, order_date) > '2026-12-31' THEN 1 ELSE 0 END) AS outside_2026_dates,
    SUM(CASE WHEN TRY_CONVERT(DATE, order_date) > '2026-12-01' THEN 1 ELSE 0 END) AS dates_after_cutoff
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 3. NULL and blank ('') counts across all 20 planned columns
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN order_id IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), order_id))) = '' THEN 1 ELSE 0 END) AS null_or_blank_order_id,
    SUM(CASE WHEN order_date IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), order_date))) = '' THEN 1 ELSE 0 END) AS null_or_blank_order_date,
    SUM(CASE WHEN warehouse_id IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_id))) = '' THEN 1 ELSE 0 END) AS null_or_blank_warehouse_id,
    SUM(CASE WHEN warehouse_city IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_city))) = '' THEN 1 ELSE 0 END) AS null_or_blank_warehouse_city,
    SUM(CASE WHEN order_priority IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), order_priority))) = '' THEN 1 ELSE 0 END) AS null_or_blank_order_priority,
    SUM(CASE WHEN warehouse_processing_hours IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_processing_hours))) = '' THEN 1 ELSE 0 END) AS null_or_blank_proc_hours,
    SUM(CASE WHEN shipping_method IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), shipping_method))) = '' THEN 1 ELSE 0 END) AS null_or_blank_shipping_method,
    SUM(CASE WHEN carrier IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), carrier))) = '' THEN 1 ELSE 0 END) AS null_or_blank_carrier,
    SUM(CASE WHEN distance_km IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), distance_km))) = '' THEN 1 ELSE 0 END) AS null_or_blank_distance_km,
    SUM(CASE WHEN order_value_usd IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), order_value_usd))) = '' THEN 1 ELSE 0 END) AS null_or_blank_order_value,
    SUM(CASE WHEN shipping_cost_usd IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), shipping_cost_usd))) = '' THEN 1 ELSE 0 END) AS null_or_blank_shipping_cost,
    SUM(CASE WHEN promised_delivery_days IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), promised_delivery_days))) = '' THEN 1 ELSE 0 END) AS null_or_blank_promised_days,
    SUM(CASE WHEN actual_delivery_days IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), actual_delivery_days))) = '' THEN 1 ELSE 0 END) AS null_or_blank_actual_days,
    SUM(CASE WHEN late_delivery IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), late_delivery))) = '' THEN 1 ELSE 0 END) AS null_or_blank_late_delivery,
    SUM(CASE WHEN delivery_delay_days IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_delay_days))) = '' THEN 1 ELSE 0 END) AS null_or_blank_delay_days,
    SUM(CASE WHEN customer_rating IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), customer_rating))) = '' THEN 1 ELSE 0 END) AS null_or_blank_customer_rating,
    SUM(CASE WHEN return_requested IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), return_requested))) = '' THEN 1 ELSE 0 END) AS null_or_blank_return_requested,
    SUM(CASE WHEN weather_condition IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), weather_condition))) = '' THEN 1 ELSE 0 END) AS null_or_blank_weather_condition,
    SUM(CASE WHEN delivery_status IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_status))) = '' THEN 1 ELSE 0 END) AS null_or_blank_delivery_status,
    SUM(CASE WHEN delivery_attempts IS NULL OR LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_attempts))) = '' THEN 1 ELSE 0 END) AS null_or_blank_delivery_attempts
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 4. Distinct values & leading/trailing whitespace check for categorical columns
SELECT 'warehouse_id' AS col_name, CONVERT(VARCHAR(100), warehouse_id) AS raw_val,
       CASE WHEN CONVERT(VARCHAR(100), warehouse_id) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_id))) THEN 1 ELSE 0 END AS has_whitespace,
       COUNT(*) AS row_cnt
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY warehouse_id

UNION ALL
SELECT 'warehouse_city', CONVERT(VARCHAR(100), warehouse_city),
       CASE WHEN CONVERT(VARCHAR(100), warehouse_city) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_city))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY warehouse_city

UNION ALL
SELECT 'order_priority', CONVERT(VARCHAR(100), order_priority),
       CASE WHEN CONVERT(VARCHAR(100), order_priority) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), order_priority))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY order_priority

UNION ALL
SELECT 'shipping_method', CONVERT(VARCHAR(100), shipping_method),
       CASE WHEN CONVERT(VARCHAR(100), shipping_method) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), shipping_method))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY shipping_method

UNION ALL
SELECT 'carrier', CONVERT(VARCHAR(100), carrier),
       CASE WHEN CONVERT(VARCHAR(100), carrier) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), carrier))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY carrier

UNION ALL
SELECT 'late_delivery', CONVERT(VARCHAR(100), late_delivery),
       CASE WHEN CONVERT(VARCHAR(100), late_delivery) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), late_delivery))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY late_delivery

UNION ALL
SELECT 'return_requested', CONVERT(VARCHAR(100), return_requested),
       CASE WHEN CONVERT(VARCHAR(100), return_requested) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), return_requested))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY return_requested

UNION ALL
SELECT 'weather_condition', CONVERT(VARCHAR(100), weather_condition),
       CASE WHEN CONVERT(VARCHAR(100), weather_condition) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), weather_condition))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY weather_condition

UNION ALL
SELECT 'delivery_status', CONVERT(VARCHAR(100), delivery_status),
       CASE WHEN CONVERT(VARCHAR(100), delivery_status) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_status))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY delivery_status

UNION ALL
SELECT 'delivery_attempts', CONVERT(VARCHAR(100), delivery_attempts),
       CASE WHEN CONVERT(VARCHAR(100), delivery_attempts) <> LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_attempts))) THEN 1 ELSE 0 END,
       COUNT(*)
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY delivery_attempts

ORDER BY col_name, row_cnt DESC;

-- 5. Numeric MIN, MAX, AVG, conversion failures, and zero/negative counts
--    TRY_CONVERT to DECIMAL(18,4) catches non-numeric text safely.
SELECT
    'warehouse_processing_hours' AS metric_name,
    MIN(TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours)) AS min_val,
    MAX(TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours)) AS max_val,
    AVG(TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours)) AS avg_val,
    SUM(CASE WHEN warehouse_processing_hours IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), warehouse_processing_hours))) <> '' AND TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours) IS NULL THEN 1 ELSE 0 END) AS failed_conversions,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours) < 0 THEN 1 ELSE 0 END) AS negative_cnt,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), warehouse_processing_hours) = 0 THEN 1 ELSE 0 END) AS zero_cnt
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'distance_km',
    MIN(TRY_CONVERT(DECIMAL(18,4), distance_km)),
    MAX(TRY_CONVERT(DECIMAL(18,4), distance_km)),
    AVG(TRY_CONVERT(DECIMAL(18,4), distance_km)),
    SUM(CASE WHEN distance_km IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), distance_km))) <> '' AND TRY_CONVERT(DECIMAL(18,4), distance_km) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), distance_km) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), distance_km) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'order_value_usd',
    MIN(TRY_CONVERT(DECIMAL(18,4), order_value_usd)),
    MAX(TRY_CONVERT(DECIMAL(18,4), order_value_usd)),
    AVG(TRY_CONVERT(DECIMAL(18,4), order_value_usd)),
    SUM(CASE WHEN order_value_usd IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), order_value_usd))) <> '' AND TRY_CONVERT(DECIMAL(18,4), order_value_usd) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), order_value_usd) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), order_value_usd) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'shipping_cost_usd',
    MIN(TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd)),
    MAX(TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd)),
    AVG(TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd)),
    SUM(CASE WHEN shipping_cost_usd IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), shipping_cost_usd))) <> '' AND TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'promised_delivery_days',
    MIN(TRY_CONVERT(DECIMAL(18,4), promised_delivery_days)),
    MAX(TRY_CONVERT(DECIMAL(18,4), promised_delivery_days)),
    AVG(TRY_CONVERT(DECIMAL(18,4), promised_delivery_days)),
    SUM(CASE WHEN promised_delivery_days IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), promised_delivery_days))) <> '' AND TRY_CONVERT(DECIMAL(18,4), promised_delivery_days) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), promised_delivery_days) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), promised_delivery_days) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'actual_delivery_days',
    MIN(TRY_CONVERT(DECIMAL(18,4), actual_delivery_days)),
    MAX(TRY_CONVERT(DECIMAL(18,4), actual_delivery_days)),
    AVG(TRY_CONVERT(DECIMAL(18,4), actual_delivery_days)),
    SUM(CASE WHEN actual_delivery_days IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), actual_delivery_days))) <> '' AND TRY_CONVERT(DECIMAL(18,4), actual_delivery_days) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), actual_delivery_days) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), actual_delivery_days) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'delivery_delay_days',
    MIN(TRY_CONVERT(DECIMAL(18,4), delivery_delay_days)),
    MAX(TRY_CONVERT(DECIMAL(18,4), delivery_delay_days)),
    AVG(TRY_CONVERT(DECIMAL(18,4), delivery_delay_days)),
    SUM(CASE WHEN delivery_delay_days IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_delay_days))) <> '' AND TRY_CONVERT(DECIMAL(18,4), delivery_delay_days) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), delivery_delay_days) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), delivery_delay_days) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'customer_rating',
    MIN(TRY_CONVERT(DECIMAL(18,4), customer_rating)),
    MAX(TRY_CONVERT(DECIMAL(18,4), customer_rating)),
    AVG(TRY_CONVERT(DECIMAL(18,4), customer_rating)),
    SUM(CASE WHEN customer_rating IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), customer_rating))) <> '' AND TRY_CONVERT(DECIMAL(18,4), customer_rating) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), customer_rating) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), customer_rating) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026]

UNION ALL
SELECT 'delivery_attempts',
    MIN(TRY_CONVERT(DECIMAL(18,4), delivery_attempts)),
    MAX(TRY_CONVERT(DECIMAL(18,4), delivery_attempts)),
    AVG(TRY_CONVERT(DECIMAL(18,4), delivery_attempts)),
    SUM(CASE WHEN delivery_attempts IS NOT NULL AND LTRIM(RTRIM(CONVERT(VARCHAR(100), delivery_attempts))) <> '' AND TRY_CONVERT(DECIMAL(18,4), delivery_attempts) IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), delivery_attempts) < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), delivery_attempts) = 0 THEN 1 ELSE 0 END)
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 6. Primary key / grain check on order_id
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_order_ids
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 7. Delivery logic consistency (late flag vs. delay days vs. promised/actual)
--    Every count except early_orders / early_orders_delay_floored_at_zero
--    is expected to be 0 if the source fields agree with each other.
SELECT
    SUM(CASE WHEN TRY_CONVERT(INT, late_delivery) = 1 AND TRY_CONVERT(INT, delivery_delay_days) <= 0 THEN 1 ELSE 0 END) AS late_flag_but_no_delay,
    SUM(CASE WHEN TRY_CONVERT(INT, late_delivery) = 0 AND TRY_CONVERT(INT, delivery_delay_days) > 0 THEN 1 ELSE 0 END) AS ontime_flag_but_has_delay,
    SUM(CASE WHEN (TRY_CONVERT(INT, late_delivery) = 1 AND TRY_CONVERT(INT, actual_delivery_days) <= TRY_CONVERT(INT, promised_delivery_days))
               OR (TRY_CONVERT(INT, late_delivery) = 0 AND TRY_CONVERT(INT, actual_delivery_days) > TRY_CONVERT(INT, promised_delivery_days))
             THEN 1 ELSE 0 END) AS late_flag_disagrees_with_actual_vs_promised,
    SUM(CASE WHEN TRY_CONVERT(INT, actual_delivery_days) > TRY_CONVERT(INT, promised_delivery_days)
              AND TRY_CONVERT(INT, actual_delivery_days) - TRY_CONVERT(INT, promised_delivery_days) <> TRY_CONVERT(INT, delivery_delay_days)
             THEN 1 ELSE 0 END) AS delay_days_not_equal_to_variance,
    SUM(CASE WHEN TRY_CONVERT(INT, actual_delivery_days) < TRY_CONVERT(INT, promised_delivery_days) THEN 1 ELSE 0 END) AS early_orders,
    SUM(CASE WHEN TRY_CONVERT(INT, actual_delivery_days) < TRY_CONVERT(INT, promised_delivery_days)
              AND TRY_CONVERT(INT, delivery_delay_days) = 0 THEN 1 ELSE 0 END) AS early_orders_delay_floored_at_zero
FROM [OpenData].[ECommerceDeliveryShippingData2026];

-- 8. delivery_status vs. late_delivery flag (do the two fields tell the same story?)
SELECT
    LTRIM(RTRIM(delivery_status)) AS delivery_status,
    TRY_CONVERT(INT, late_delivery) AS late_delivery,
    COUNT(*) AS order_count
FROM [OpenData].[ECommerceDeliveryShippingData2026]
GROUP BY LTRIM(RTRIM(delivery_status)), TRY_CONVERT(INT, late_delivery)
ORDER BY delivery_status, late_delivery;

-- 9. 'In Transit' orders that already carry an actual delivery time,
--    and how many of them were ordered on or before the 2026-12-01 cutoff
SELECT
    COUNT(*) AS in_transit_orders,
    SUM(CASE WHEN actual_delivery_days IS NOT NULL THEN 1 ELSE 0 END) AS in_transit_with_actual_days,
    SUM(CASE WHEN TRY_CONVERT(DATE, order_date) <= '2026-12-01' THEN 1 ELSE 0 END) AS in_transit_ordered_on_or_before_cutoff
FROM [OpenData].[ECommerceDeliveryShippingData2026]
WHERE LTRIM(RTRIM(delivery_status)) = 'In Transit';

-- 10. Shipping cost ceiling check (max shipping_cost_usd is exactly 500.00)
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), shipping_cost_usd) = 500 THEN 1 ELSE 0 END) AS orders_at_500
FROM [OpenData].[ECommerceDeliveryShippingData2026];

/* ============================================================================
   PROFILING SUMMARY & DATA CLEANING DECISIONS
   - Row count & grain: 50,000 rows and 50,000 distinct order_id values;
     confirmed grain is 1 row per order with no duplicate order IDs.
   - Date range & anomalies: order_date spans 2026-01-01 through 2026-12-31
     with 0 failed TRY_CONVERT(DATE, ...) conversions and 0 dates outside
     2026. The dataset covers the full calendar year, so 4,161 rows are dated
     after the 2026-12-01 project cutoff. These are not errors; all rows are
     retained for full-year trend analysis and flagged as a caveat.
   - Nulls / blanks / 'N/A' / 'Unknown': 0 NULL or blank values across all 20
     planned columns, and no placeholder strings ('N/A', 'Unknown', etc.)
     found in the profiled categorical columns.
   - Category values & whitespace: 0 rows flagged with leading or trailing
     whitespace. Values are clean across 10 warehouses/cities (WH-001 through
     WH-010), 4 order_priority tiers, 5 shipping_method values, 8 carriers,
     6 weather_condition values, 4 delivery_status values, and binary 0/1
     flags for late_delivery and return_requested.
   - Numeric ranges, zeros, negatives, TRY_CONVERT failures: 0 failed numeric
     conversions and 0 negative values across all 9 numeric metrics. Zeros
     appear legitimately in promised_delivery_days (557, all Same Day),
     actual_delivery_days (552), and delivery_delay_days (21,838, matching
     late_delivery = 0). delivery_attempts ranges from 1 to 3 (292 orders
     needed 3 attempts). customer_rating ranges from 1 to 5.
   - Shipping cost ceiling: shipping_cost_usd ranges from $4.05 to $500.00,
     and 658 orders (1.3%) sit at exactly $500.00. This looks like an upper
     cap in the source data rather than a natural distribution, so values
     in the top cost band understate true shipping cost. All rows are
     retained and the cap is documented as a limitation.
   - Delivery logic consistency: late_delivery agrees with actual vs.
     promised days on every row, and delivery_delay_days equals the variance
     on every late row (0 mismatches). 5,538 orders arrived early and all
     have delivery_delay_days floored at 0, so early arrival is only visible
     through actual - promised (ScheduleVarianceDays in the view).
   - delivery_status vs. late_delivery: 4,460 orders (8.9%) have a status
     that contradicts their recorded outcome. 450 'Delayed' orders are
     flagged on time; all 4,007 'In Transit' orders already carry actual
     delivery days and a final late flag (3,652 of them were ordered on or
     before the 2026-12-01 cutoff, so they are not simply recent orders);
     and 3 'Failed Delivery' orders carry delivery days. In addition,
     delivery_status does not distinguish late deliveries: only 1,806 orders
     are marked 'Delayed' versus 28,162 flagged late, and 23,902 'Delivered'
     orders are late (consistent, but the status field alone understates
     lateness). late_delivery is treated as the authoritative outcome (it
     ties exactly to actual vs. promised days); delivery_status is retained
     in the view and contradictions are reported rather than corrected.
   - Cleaning plan for Analytics.vw_FulfillmentOperations: keep single-order
     grain (no joins that multiply rows), apply LTRIM(RTRIM(...)), explicit
     type conversions and NULL-safe CASE logic (unknown values are labeled
     'Unknown', never defaulted to Late or On Time), retain all 50,000 rows,
     and avoid ORDER BY inside the view.
   ============================================================================ */
