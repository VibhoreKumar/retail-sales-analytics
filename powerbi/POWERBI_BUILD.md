# Power BI Desktop build guide

A native `.pbix` is an application-authored binary report file. This project includes the model plan and DAX; create/save the actual PBIX in Power BI Desktop after loading your cleaned CSV or MySQL view.

## Data model
- Load `data/cleaned/superstore_cleaned.csv` (recommended) or `vw_monthly_summary` plus the detailed `retail_sales` table.
- Ensure `Order Date` and `Ship Date` are Date type; Sales and Profit are Decimal Number; Quantity is Whole Number; Discount is Decimal Number.
- Create a Date table and mark it as the date table:
```DAX
Date = CALENDARAUTO()
```
- Create relationship `Date[Date]` (one) to `Orders[Order Date]` (many). Use single-direction filtering.
- Add calculated columns:
```DAX
Year = YEAR(Orders[Order Date])
Month = FORMAT(Orders[Order Date], "MMM")
Year Month = FORMAT(Orders[Order Date], "YYYY-MM")
Delivery Days = DATEDIFF(Orders[Order Date], Orders[Ship Date], DAY)
```
Sort `Date[Month Name]` by `Date[Month Number]` if you add those date table columns.

## DAX measures
```DAX
Total Sales = SUM(Orders[Sales])

Total Profit = SUM(Orders[Profit])

Profit Margin % = DIVIDE([Total Profit], [Total Sales])

Total Orders = DISTINCTCOUNT(Orders[Order ID])

Avg Order Value = DIVIDE([Total Sales], [Total Orders])

Sales LY =
CALCULATE(
    [Total Sales],
    SAMEPERIODLASTYEAR('Date'[Date])
)

YoY Growth % =
DIVIDE([Total Sales] - [Sales LY], [Sales LY])

Avg Discount = AVERAGE(Orders[Discount])

Loss-Making Lines =
CALCULATE(
    COUNTROWS(Orders),
    FILTER(Orders, Orders[Profit] < 0)
)

Repeat Customers =
COUNTROWS(
    FILTER(
        VALUES(Orders[Customer ID]),
        CALCULATE(DISTINCTCOUNT(Orders[Order ID])) > 1
    )
)
```

## Page 1 — Overview
- KPI cards: Total Sales, Total Profit, Profit Margin %, Total Orders.
- Line chart: Date[Year Month] by Total Sales and Total Profit.
- Bar chart: Category by Total Sales.
- Slicers: Year, Region, Category.

## Page 2 — Product and Region
- Horizontal bar: Sub-Category by Total Profit; conditional formatting to distinguish negative values.
- Bar chart or filled map: Region by Total Sales / Total Profit.
- Scatter: Discount (X), Profit (Y), Sales (bubble size), Category (legend).
- Table: Product Name, Sales, Profit, Discount.

## Page 3 — Customers
- Bar chart: Top 10 Customer Name by Total Sales (visual-level Top N filter).
- Donut: Segment by Total Sales.
- Cards: Repeat Customers and customer count.
- Table: Customer Name, Total Orders, Total Sales, Profit.

## Finish
1. Apply consistent number formatting (currency, percentage, thousands separators).
2. Add meaningful chart titles and alt text.
3. Test slicers across all visuals.
4. Save as `powerbi/dashboard.pbix`.
5. Export each page as PNG into `images/`.
