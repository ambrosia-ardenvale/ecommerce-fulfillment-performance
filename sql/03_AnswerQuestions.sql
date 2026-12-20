/*
================================================================================
FILE:       03_AnswerQuestions.sql
VIEW USED:  Analytics.vw_FulfillmentOperations
AUTHOR:     Ambrosia Ardenvale-Wood
CREATED:    12/01/2026
UPDATED:    12/02/2026
PURPOSE:    Answers all 5 final project questions using short queries against
            Analytics.vw_FulfillmentOperations to verify accuracy and
            readiness for Week 11 Power BI reporting. Late and return rates
            are calculated as SUM(flag) / COUNT(*) (never an average of
            row-level rates).
================================================================================
*/

-- Q1: Which warehouses have the highest average warehouse_processing_hours and
--     late_delivery rate, and how do those metrics vary by order_priority?
SELECT
    WarehouseID,
    WarehouseCity,
    OrderPriority,
    COUNT(*) AS TotalOrders,
    CAST(AVG(WarehouseProcessingHours) AS DECIMAL(10, 2)) AS AvgProcessingHours,
    CAST(100.0 * SUM(IsLateDelivery) / COUNT(*) AS DECIMAL(5, 2)) AS LateDeliveryRatePct
FROM Analytics.vw_FulfillmentOperations
GROUP BY WarehouseID, WarehouseCity, OrderPriority
ORDER BY WarehouseID, AvgProcessingHours DESC;

-- Q2: How have monthly late_delivery rates and average shipping_cost_usd
--     trended over time in 2026?
SELECT
    DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS OrderMonth,
    COUNT(*) AS TotalOrders,
    CAST(100.0 * SUM(IsLateDelivery) / COUNT(*) AS DECIMAL(5, 2)) AS LateDeliveryRatePct,
    CAST(AVG(ShippingCostUSD) AS DECIMAL(10, 2)) AS AvgShippingCostUSD
FROM Analytics.vw_FulfillmentOperations
GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)
ORDER BY OrderMonth;

-- Q3: Do higher shipping cost bands correspond to a lower late_delivery rate
--     or return_requested rate?
SELECT
    ShippingCostBand,
    COUNT(*) AS TotalOrders,
    CAST(100.0 * SUM(IsLateDelivery) / COUNT(*) AS DECIMAL(5, 2)) AS LateDeliveryRatePct,
    CAST(100.0 * SUM(IsReturnRequested) / COUNT(*) AS DECIMAL(5, 2)) AS ReturnRatePct
FROM Analytics.vw_FulfillmentOperations
GROUP BY ShippingCostBand
ORDER BY ShippingCostBand;

-- Q4: What are the top 10 warehouse-and-shipping-method combinations ranked
--     by total shipping_cost_usd, and what are their late delivery rates?
SELECT TOP 10
    WarehouseID,
    WarehouseCity,
    ShippingMethod,
    COUNT(*) AS TotalOrders,
    CAST(SUM(ShippingCostUSD) AS DECIMAL(12, 2)) AS TotalShippingCostUSD,
    CAST(100.0 * SUM(IsLateDelivery) / COUNT(*) AS DECIMAL(5, 2)) AS LateDeliveryRatePct
FROM Analytics.vw_FulfillmentOperations
GROUP BY WarehouseID, WarehouseCity, ShippingMethod
ORDER BY TotalShippingCostUSD DESC;

-- Q5: Which orders have a delivery_status that contradicts their recorded
--     delivery outcome (for example, 'In Transit' orders with delivery days
--     already recorded, or 'Delayed' orders flagged as on time)?
SELECT
    DeliveryStatusCheck,
    COUNT(*) AS OrderCount,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS PctOfOrders
FROM Analytics.vw_FulfillmentOperations
GROUP BY DeliveryStatusCheck
ORDER BY OrderCount DESC;
