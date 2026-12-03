<div align="center">
  <h1>Global Electronics Retail Sales Analysis</h1>
  <p>
    An analytics project exploring sales, gross profit, products, brands, stores, and countries across a global electronics retailer, with an initial investigation of monthly seasonality and holiday effects.
  </p>
  <p>
    <img src="https://img.shields.io/badge/PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
    <img src="https://custom-icon-badges.demolab.com/badge/Visualization-Power%20BI-F2C811?style=for-the-badge&logo=power-bi&logoColor=black" alt="Power BI" />
    <img src="https://img.shields.io/badge/Data-CSV-2B2B2B?style=for-the-badge&logo=csv&logoColor=white" alt="CSV" />
  </p>
</div>

---

## Contents

- [Project goals](#project-goals)
- [Current findings](#current-findings)
- [Data](#data)
- [Repository structure](#repository-structure)
- [Analysis and calculations](#analysis-and-calculations)
- [Reports and visualizations](#reports-and-visualizations)
- [Limitations and next steps](#limitations-and-next-steps)
- [Tools](#tools)
- [Running the SQL](#running-the-sql)

## Project goals

This project investigates how sales volume and gross profit vary across time and across the retailer's products, brands, stores, and countries. A particular question is whether monthly performance can be compared with a baseline and whether local public holidays help explain seasonal changes.

Questions explored include:

1. How do units sold, sales revenue, cost of goods sold, and gross profit vary by month and year?
2. Which products and brands contribute the most gross profit, and how are products distributed under an ABC/Pareto classification?
3. How do store and country results compare after accounting for the number of stores and, where available, floor area?
4. Do holiday patterns by country provide useful context for monthly sales variation?

## Current findings

The initial monthly baseline was based on March and August, identified as months with relatively few holidays in the available country holiday list. The notes report average values of **3.21 and 3.08 units**, and **561.03 and 501.05 in gross profit**, respectively, for those months.

The monthly results did not follow the expected low-holiday baseline pattern: the highest gross-profit values were observed in **February, March, and April**. This suggests that a simple comparison by the number of holidays across all countries is insufficient. A stronger analysis should match holidays to the countries where stores operate and account for the number and composition of stores in each country.

These are exploratory observations, not evidence that holidays cause changes in sales. The averages should also be interpreted in light of the aggregation level used in the source queries; an average over transaction lines is not the same as average monthly performance for a store or for the whole chain.

## Data

The source tables are stored in [`сирі дані джерело/`](сирі%20дані%20джерело/):

| File | Contents | Rows in current file |
| :--- | :--- | ---: |
| `Sales.csv` | Order line, dates, customer, store, product, quantity, and transaction currency | 62,884 |
| `Products.csv` | Product, brand, color, category, subcategory, unit cost, and unit price in USD | 2,517 |
| `Stores.csv` | Store country, state, floor area, and opening date | 67 |
| `Customers.csv` | Customer attributes and location | 15,266 |
| `Exchange_Rates.csv` | Currency exchange rates by date | 11,215 |
| `Data_Dictionary.csv` | Descriptions of source fields | 37 |

Row counts reflect the files currently in the repository. `Sales.csv` contains line items: an order can have multiple rows. The provided holiday files, in [`свята/`](свята/), cover **2026** and should be treated as reference material; they do not provide a complete holiday history for all sales years.

## Repository structure

```text
.
├── сирі дані джерело/                 # Original CSV tables and data dictionary
├── свята/                             # Holiday calendars for 2026
├── select data/                       # Query outputs, exploratory charts, notes, and report
├── проект по аналізу/                 # Product, brand, category, store, and country analysis
├── головне.pbix                       # Main Power BI report
├── curency.pbix                       # Currency-related Power BI report
├── Книга1.xlsx                        # Supporting workbook
├── normalize_retail.sql               # PostgreSQL dimension normalization and relationships
├── clining_code.sql                   # Customer-name normalization draft
├── join_code.sql                      # Example query joining customer dimensions
└── README.md
```

Selected analysis assets include:

- [`проект по аналізу/profitability_analysis.sql`](проект%20по%20аналізу/profitability_analysis.sql) — reusable sales-line view and profitability queries for products, ABC/Pareto classes, brands, categories, stores, and countries.
- [`select data/опис аномалії з місяцями.txt`](select%20data/опис%20аномалії%20з%20місяцями.txt) — notes on the monthly baseline and unexpected peaks.
- Power BI reports in the repository root and in `select data/` and `проект по аналізу/`.
- CSV extracts and PNG charts in `select data/` and `проект по аналізу/`.

## Analysis and calculations

The profitability analysis works at the sales-line level and defines:

```text
revenue      = unit_price_usd × quantity
total_cost   = unit_cost_usd × quantity
gross_profit = (unit_price_usd − unit_cost_usd) × quantity
margin_pct   = SUM(gross_profit) / SUM(revenue) × 100
```

Here, **gross profit** is the difference between product sales revenue and product cost. It does not include other operating expenses, so it should not be described as net profit. The analysis script aggregates these measures by product, brand, category, store, and country. Its ABC/Pareto query ranks products by gross profit and labels cumulative contribution bands.

The normalization script creates or populates product and store dimensions and adds relationships to the existing sales, product, customer, and currency tables. It expects a PostgreSQL database with the source tables already loaded; review its assumptions and source table/column names before running it.

## Reports and visualizations

Open the `.pbix` files with Power BI Desktop to explore the reports. CSV extracts and exported chart images are available alongside the relevant analysis in `select data/` and `проект по аналізу/`. The Power BI files may require a configured data source and may need their queries refreshed in your environment.

## Limitations and next steps

- The holiday calendars currently included are for 2026 only, so they cannot explain sales patterns across other years without additional holiday data.
- Holiday counts should be aligned to each store's country and sales date. Country-level results should account for store counts and ideally store size and operating period.
- Define the unit of analysis before comparing averages: sales line, order, store-month, or chain-month. Report both monthly chain totals and comparable store-level averages where useful.
- Compare the same calendar month across years to separate seasonal patterns from overall business growth or changes in the store network.
- Validate currency conversion by transaction date and currency, and inspect missing values, duplicate keys, returns, and unusual quantities.
- The monthly baseline is exploratory. It does not establish a causal holiday effect or a statistically validated anomaly threshold.

## Tools

- **PostgreSQL** for data preparation, joins, aggregation, and analysis
- **Power BI Desktop** for interactive reports
- **CSV** for source tables and analytical extracts
- **Excel** for supporting workbook work

## Running the SQL

The SQL files target PostgreSQL. Start with the source tables loaded into the expected schema, then inspect the relevant script for required table names and prerequisites. `normalize_retail.sql` uses the `psql` client-side `\copy` command and expects the referenced CSV files to be available to the client. Run it only after adapting the file paths and confirming that its expected tables and columns match your database.
