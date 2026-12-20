# DAX Measures: E-Commerce Fulfillment Performance 2026

The Power BI semantic model behind the report has one fact table, two lookup tables for sort order and a date table. It holds 24 measures. This file lists them by purpose and explains the techniques that were less obvious to get right.

## Model at a glance

| Table | Source | Role |
|---|---|---|
| `Orders` | SQL view `Analytics.vw_FulfillmentOperations` (50,000 rows, one per order) | Fact table. Power Query loads the view with no further transformation. |
| `Date Table` | DAX (`CALENDAR`) | Marked as the date table. One-to-many to `Orders[OrderDate]`, single direction. |
| `Priority Levels` | DAX (`DATATABLE`) | Gives Urgent, High, Normal, Low a fixed display order. One-to-many to `Orders[OrderPriority]`. |
| `Timing Levels` | DAX (`DATATABLE`) | Gives Late, On Time (Exact), Early a fixed display order. One-to-many to `Orders[DeliveryTimingStatus]`. |

```dax
Date Table =
ADDCOLUMNS(
    CALENDAR(DATE(2026, 1, 1), DATE(2026, 12, 31)),
    "Month", FORMAT([Date], "mm - mmm"),
    "Weekday", FORMAT([Date], "ddd")
)
```

Rates throughout use `DIVIDE`, which returns blank instead of an error when the denominator is zero. Numeric columns that should never be summed (ratings, delivery days) are set to "Don't summarize" so that only these explicit measures are used.

## Measures by purpose

### Volume and rates

| Measure | DAX | Format |
|---|---|---|
| Total Orders | `COUNTROWS(Orders)` | `#,0` |
| Late Orders | `SUM(Orders[IsLateDelivery])` | `#,0` |
| Late Delivery Rate | `DIVIDE([Late Orders], [Total Orders])` | `0.0%` |
| Return Rate | `DIVIDE(SUM(Orders[IsReturnRequested]), [Total Orders])` | `0.0%` |
| Avg Customer Rating | `AVERAGE(Orders[CustomerRating])` | `0.00` |

`IsLateDelivery` and `IsReturnRequested` are 0/1 columns built in the SQL view, so summing them counts orders and dividing by `Total Orders` gives a rate.

### Cost and processing

| Measure | DAX | Format |
|---|---|---|
| Avg Shipping Cost | `AVERAGE(Orders[ShippingCostUSD])` | currency, 2 decimals |
| Total Shipping Cost | `SUM(Orders[ShippingCostUSD])` | currency, 2 decimals |
| Avg Processing Hours | `AVERAGE(Orders[WarehouseProcessingHours])` | `0.00` |
| Spend Share % | see below | `0.0%` |
| Lane Spend Rank | see below | `0` |

```dax
Spend Share % =
DIVIDE(
    [Total Shipping Cost],
    CALCULATE([Total Shipping Cost], ALLSELECTED(Orders[ShippingMethod]))
)
```

`ALLSELECTED` removes the shipping-method breakdown from the denominator but keeps the report's slicers, so shares always add up to 100% of whatever the viewer has selected.

```dax
Lane Spend Rank =
RANKX(
    CROSSJOIN(
        ALLSELECTED(Orders[WarehouseID]),
        ALLSELECTED(Orders[WarehouseCity]),
        ALLSELECTED(Orders[ShippingMethod])
    ),
    [Total Shipping Cost],
    ,
    DESC,
    DENSE
)
```

Ranks every warehouse and shipping-method combination (a "lane") by total shipping cost. It supports the Top 10 table on the Cost & Carriers page. `DENSE` means ties do not skip rank numbers.

### Promise vs. actual delivery

| Measure | DAX | Format |
|---|---|---|
| Avg Promised Days | `AVERAGE(Orders[PromisedDeliveryDays])` | `0.0` |
| Avg Actual Days | `AVERAGE(Orders[ActualDeliveryDays])` | `0.0` |
| Avg Days Over Promise | `[Avg Actual Days] - [Avg Promised Days]` | `0.0` |

### Delivery timing

| Measure | DAX | Format |
|---|---|---|
| Early Orders | `CALCULATE([Total Orders], Orders[DeliveryTimingStatus] = "Early")` | `#,0` |
| Early Delivery % | `DIVIDE(CALCULATE([Total Orders], Orders[DeliveryTimingStatus] = "Early"), [Total Orders])` | `0.0%` |
| Timing Share % | see below | `0.0%` |

```dax
Timing Share % =
DIVIDE(
    [Total Orders],
    CALCULATE([Total Orders], REMOVEFILTERS('Timing Levels'))
)
```

### Data quality and caveats

| Measure | DAX | Format |
|---|---|---|
| Status Conflict Orders | `CALCULATE([Total Orders], Orders[DeliveryStatusCheck] <> "Consistent")` | `#,0` |
| Status Conflict % | `DIVIDE([Status Conflict Orders], [Total Orders])` | `0.0%` |
| Share of Conflicts % | `DIVIDE([Total Orders], [Status Conflict Orders])` | `0.0%` |
| Orders At $500 Cap | `CALCULATE([Total Orders], Orders[ShippingCostUSD] = 500)` | `#,0` |
| Orders After Cutoff | `CALCULATE([Total Orders], Orders[OrderDate] > DATE(2026, 12, 1))` | `#,0` |

These count the issues found while profiling the data in SQL: 4,460 orders whose delivery status conflicts with their outcome, 658 orders at the $500 shipping-cost ceiling and 4,161 orders dated after the December 1 project cutoff.

### Display helpers

| Measure | DAX |
|---|---|
| Early Orders (Display) | `FORMAT([Early Orders], "#,0")` |
| Orders At Cap (Display) | `FORMAT([Orders At $500 Cap], "#,0")` |
| Orders After Cutoff (Display) | `FORMAT([Orders After Cutoff], "#,0")` |

These return text so the card visual shows the full number (5,538) instead of a shortened one (5.5K). They are for display only and should not be used in calculations.

## Problems found and fixed

**1. Sort order from a lookup table, not a calculated column.**
Order priority sorts alphabetically (High, Low, Normal, Urgent) by default. The first attempt was a calculated sort column on `Orders[OrderPriority]`, then sorting that column by it, which raised "a circular dependency was detected." The fix was a small lookup table related to the fact table:

```dax
Priority Levels =
DATATABLE(
    "Priority", STRING,
    "Sort", INTEGER,
    {
        {"Urgent", 1},
        {"High", 2},
        {"Normal", 3},
        {"Low", 4}
    }
)
```

`Priority` is sorted by `Sort` and used on axes and slicers. `Timing Levels` works the same way for Late, On Time (Exact) and Early.

**2. A share that showed 100% in every category.**
`Timing Share %` first removed the filter only on `Orders[DeliveryTimingStatus]`. But the chart's legend came from `Timing Levels`, and its filter reached `Orders` through the relationship, so the denominator still shrank to each category and every share was 100%. Removing the filter on the table that supplies the legend (`REMOVEFILTERS('Timing Levels')`) fixed it.

**3. A tooltip that showed 111.31%.**
`Status Conflict %` was used in a tooltip on a chart split by `DeliveryStatusCheck`. The numerator, `[Status Conflict Orders]`, sets its own filter on that same column (`<> "Consistent"`), and `CALCULATE` replaces the chart's category filter with it, so it always counted all 4,460 conflicts. The denominator, `[Total Orders]`, still respected the category (4,007 for "In Transit"), so the result was 4,460 / 4,007 = 111.31%. The fix was a separate measure, `Share of Conflicts %`, with the terms the right way round: the category's orders divided by all conflicts.

## Validation

The report's numbers were reconciled to the SQL results and to the source CSV: 50,000 total orders, a 56.32% late rate, a 17.25% return rate, 4,460 status conflicts (8.92%), 5,538 early orders, 658 orders at the $500 cap and 4,161 orders after the cutoff. A direct SQL query on the view returned the same total and late rate as the report's cards.
