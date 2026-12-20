/*
================================================================================
VIEW:       Analytics.vw_FulfillmentOperations
AUTHOR:     Ambrosia Ardenvale-Wood
CREATED:    12/01/2026
UPDATED:    12/02/2026
PURPOSE:    Provides a clean, one-row-per-order analytical view from
            [OpenData].[ECommerceDeliveryShippingData2026] with trimmed text
            fields, explicit data types, schedule variance, a shipping-cost
            band, and NULL-safe data-quality classifications to support Power
            BI reporting and answer the following 5 project questions:
            1. Which warehouses have the highest average
               warehouse_processing_hours and late_delivery rate, and how do
               those metrics vary by order_priority?
            2. How have monthly late_delivery rates and average
               shipping_cost_usd trended over time in 2026?
            3. Do higher shipping cost bands correspond to a lower
               late_delivery rate or return_requested rate?
            4. What are the top 10 warehouse-and-shipping-method combinations
               ranked by total shipping_cost_usd, and what are their late
               delivery rates?
            5. Which orders have a delivery_status that contradicts their
               recorded delivery outcome (for example, 'In Transit' orders
               with delivery days already recorded, or 'Delayed' orders
               flagged as on time)?

NOTES:      Source column cleanup decisions are documented in
            01_Profiling.sql. Each source column is converted once in the
            CROSS APPLY below and reused, so a failed conversion yields NULL
            and is labeled 'Unknown' in the classification columns rather
            than being silently counted as Late or On Time.

CHANGE LOG
--------------------------------------------------------------------------------
DATE        AUTHOR          CHANGE
12/01/2026  Ambrosia A.     Initial version with cleaned order-level fields,
                            OrderMonthStart, ScheduleVarianceDays,
                            ShippingCostPctOfOrder, DeliveryTimingStatus, and
                            data-quality classification flags
12/02/2026  Ambrosia A.     Added WeatherCondition, DeliveryStatus,
                            DeliveryAttempts, ShippingCostBand and
                            DeliveryStatusCheck. Made DeliveryTimingStatus
                            NULL-safe. Converted each source column once via
                            CROSS APPLY. Removed OrderMonthStart,
                            ShippingCostPctOfOrder, IsOnTimeDelivery,
                            HasDelayLogicMismatch and IsPostCutoffDate (unused
                            by revised questions; logic checks moved to
                            01_Profiling.sql). Revised Q3 and Q5.
================================================================================
*/

CREATE OR ALTER VIEW Analytics.vw_FulfillmentOperations
AS
SELECT
    -- Keys & Time (1 row per order)
    LTRIM(RTRIM(CONVERT(VARCHAR(50), src.order_id))) AS OrderID,
    t.OrderDt AS OrderDate,

    -- Facility & Priority Dimensions
    LTRIM(RTRIM(CONVERT(VARCHAR(20), src.warehouse_id))) AS WarehouseID,
    LTRIM(RTRIM(CONVERT(VARCHAR(50), src.warehouse_city))) AS WarehouseCity,
    LTRIM(RTRIM(CONVERT(VARCHAR(20), src.order_priority))) AS OrderPriority,

    -- Logistics, Carrier & Conditions Dimensions
    LTRIM(RTRIM(CONVERT(VARCHAR(30), src.shipping_method))) AS ShippingMethod,
    LTRIM(RTRIM(CONVERT(VARCHAR(50), src.carrier))) AS Carrier,
    LTRIM(RTRIM(CONVERT(VARCHAR(30), src.weather_condition))) AS WeatherCondition,

    -- Operational & Cost Measures
    t.ProcHours AS WarehouseProcessingHours,
    t.DistKm AS DistanceKm,
    t.OrderValue AS OrderValueUSD,
    t.ShipCost AS ShippingCostUSD,
    CASE
        WHEN t.ShipCost IS NULL THEN 'Unknown'
        WHEN t.ShipCost < 50 THEN '1. Under $50'
        WHEN t.ShipCost < 100 THEN '2. $50-$99'
        WHEN t.ShipCost < 200 THEN '3. $100-$199'
        ELSE '4. $200+'
    END AS ShippingCostBand,

    -- Delivery SLA & Outcome Measures
    t.Promised AS PromisedDeliveryDays,
    t.Actual AS ActualDeliveryDays,
    t.Actual - t.Promised AS ScheduleVarianceDays,
    t.DelayDays AS DeliveryDelayDays,
    t.LateFlag AS IsLateDelivery,
    t.Attempts AS DeliveryAttempts,
    t.Rating AS CustomerRating,
    t.ReturnFlag AS IsReturnRequested,
    t.Status AS DeliveryStatus,

    -- Data Quality & Timing Classifications
    CASE
        WHEN t.Actual IS NULL OR t.Promised IS NULL THEN 'Unknown'
        WHEN t.Actual < t.Promised THEN 'Early'
        WHEN t.Actual = t.Promised THEN 'On Time (Exact)'
        ELSE 'Late'
    END AS DeliveryTimingStatus,
    CASE
        WHEN t.Status IS NULL OR t.LateFlag IS NULL THEN 'Unknown'
        WHEN t.Status = 'In Transit' AND t.Actual IS NOT NULL THEN 'In Transit but outcome recorded'
        WHEN t.Status = 'Delayed' AND t.LateFlag = 0 THEN 'Delayed but flagged on time'
        WHEN t.Status = 'Failed Delivery' AND t.Actual IS NOT NULL THEN 'Failed but delivery days recorded'
        ELSE 'Consistent'
    END AS DeliveryStatusCheck
FROM [OpenData].[ECommerceDeliveryShippingData2026] AS src
CROSS APPLY (
    SELECT
        TRY_CONVERT(DATE, src.order_date) AS OrderDt,
        TRY_CONVERT(DECIMAL(10, 2), src.warehouse_processing_hours) AS ProcHours,
        TRY_CONVERT(DECIMAL(10, 2), src.distance_km) AS DistKm,
        TRY_CONVERT(DECIMAL(12, 2), src.order_value_usd) AS OrderValue,
        TRY_CONVERT(DECIMAL(12, 2), src.shipping_cost_usd) AS ShipCost,
        TRY_CONVERT(INT, src.promised_delivery_days) AS Promised,
        TRY_CONVERT(INT, src.actual_delivery_days) AS Actual,
        TRY_CONVERT(INT, src.delivery_delay_days) AS DelayDays,
        TRY_CONVERT(INT, src.late_delivery) AS LateFlag,
        TRY_CONVERT(INT, src.delivery_attempts) AS Attempts,
        TRY_CONVERT(DECIMAL(4, 2), src.customer_rating) AS Rating,
        TRY_CONVERT(INT, src.return_requested) AS ReturnFlag,
        LTRIM(RTRIM(CONVERT(VARCHAR(30), src.delivery_status))) AS Status
) AS t;
GO
