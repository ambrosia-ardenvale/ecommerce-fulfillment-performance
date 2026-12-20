# Power BI

- `E-Commerce_Fulfillment_Performance_2026.pbix`: the report, with data loaded. Open it in Power BI Desktop (free, Windows).
- `Fulfillment_Earth_Theme.json`: the report theme (colors and fonts).
- The report is also available as a PDF in `docs/E-Commerce_Fulfillment_Performance_2026_Report.pdf`.

**Note on refreshing:** the Orders query was built against a university-hosted SQL database that is only available during the course. The data is already loaded in the file, so the report opens and works, but **Refresh** will fail. To rebuild it yourself, point the Orders query at `data/vw_FulfillmentOperations.csv` (Home → Transform data → Orders → Source) or at your own copy of the view built with the scripts in `sql/`.
