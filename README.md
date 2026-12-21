# E-Commerce Fulfillment Performance 2026

An end-to-end analytics project: raw order data in SQL Server, a cleaned analytical view, a Power BI report, and written documentation of every cleaning decision.

**Question:** What drives late deliveries across 50,000 e-commerce orders, and where is shipping money going?

**Tools:** T-SQL (SQL Server) · Power BI (DAX) · Power BI semantic model

> The dataset is synthetic. It was chosen because it allowed a complete workflow, not because the numbers describe a real company.

## Report

The full report is in [`docs/E-Commerce_Fulfillment_Performance_2026_Report.pdf`](docs/E-Commerce_Fulfillment_Performance_2026_Report.pdf) (7 pages: Summary, Late Orders, Cost & Carriers, Trends, Data Quality, and two documentation pages).

![Summary page](docs/summary.png)
![Late Orders page](docs/late-orders.png)
![Cost and Carriers page](docs/cost-and-carriers.png)

## What I found

- **Priority and weather matter more than warehouse.** Late rates run from about 26% for Urgent orders to about 82% for Low-priority orders, while warehouses barely differ.
- **Late rate climbs with shipping cost** (about 43% in the lowest cost band to about 77% in the highest), but distance explains much of this: cost and distance correlate at 0.82, and late rate rises from about 39% in the nearest quarter of orders to about 80% in the farthest.
- **No seasonal pattern.** Monthly late rates and shipping costs do not move with the calendar.
- **About 8.9% of orders have a delivery status that conflicts with the recorded delivery days**, so the report relies on the late-delivery flag as the authoritative outcome.

## How it works

1. **Profile** the raw table (`sql/01_Profiling.sql`): types, NULLs, duplicates, date ranges, and inconsistencies.
2. **Build one clean view** (`sql/02_CreateView.sql`): one row per order, trimmed text, explicit types, schedule variance, shipping-cost bands, and NULL-safe data-quality flags.
3. **Answer five business questions** in SQL (`sql/03_AnswerQuestions.sql`), then rebuild them in Power BI and check that the numbers match.
4. **Report** in Power BI with a custom theme (`powerbi/`) and 24 documented DAX measures (`docs/DAX_Measures.md`).

A fixed cutoff of 2026-12-01 (the project start date) is used instead of `GETDATE()` so results are repeatable whenever the scripts are rerun.

## Run it yourself

Run the scripts in `sql/` in this order, against a scratch database:

1. `00_Setup.sql`: creates the `OpenData` and `Analytics` schemas
2. `00_CreateSourceTable.sql`: creates the source table
3. Load the original Kaggle CSV into `OpenData.ECommerceDeliveryShippingData2026`
4. `01_Profiling.sql`
5. `02_CreateView.sql`
6. `03_AnswerQuestions.sql`

## Data

- **Source:** [E-Commerce Delivery Analytics Dataset](https://www.kaggle.com/datasets/datascikhan/e-commerce-delivery-and-shipping-data-2026) by Shair Khan on Kaggle (50,000 synthetic orders, 2026).
- **License:** [CC0: Public Domain](https://creativecommons.org/publicdomain/zero/1.0/).
- **In this repo:** `data/vw_FulfillmentOperations.csv` is the cleaned view (50,000 rows, 24 columns) that feeds the Power BI report. To rebuild from scratch, download the original CSV from Kaggle and follow the run order above.

## Limitations

- The data is synthetic, and some fields conflict with each other (see the Data Quality page).
- Cost and lateness are linked partly through distance; this report does not prove cost causes lateness.
- Findings describe this dataset only and should not be generalized to real carriers.

## Repo layout

```
sql/       T-SQL scripts, in run order
docs/      Report PDF and DAX measure documentation
powerbi/   The .pbix report and theme file
data/      Cleaned view export (CSV) and notes on the source data
```

*Built by Ambrosia Ardenvale-Wood as a SQL for Data Analytics course project, December 2026.*
