# Lab 12 - Data Pipeline Automation: Lessons Learned

## Purpose and workflow

This lab separated a retail data pipeline into loading, transformation,
testing, reporting, and export. Python loaded CSV files into DuckDB,
dbt prepared the analytical tables and checked their quality, and Airflow
controlled task order and scheduling. Using ref() in dbt declared the
dependencies between models.

The DAG uses a daily schedule in the Asia/Jakarta timezone, with catchup
disabled. Its default retry policy allows one retry after a 20-second
delay, while dbt_test explicitly uses zero retries.

## Data cleaning

Before adding the July input, the raw sales table contained 244 rows.
Deduplication reduced this to 243 rows. Filtering negative quantities
reduced it to 242, and excluding the remaining null order date produced
241 rows in dw.fact_sales.

The staging date test returned a warning because it was configured with
severity: warn. Processing could continue, while the final fact model
excluded the row with the null date. This demonstrated how staging can
retain a problematic record for inspection while an analytical table
applies stricter filtering.

## Automation and failure recovery

Adding the supplied July CSV and rerunning the pipeline brought July into
the revenue results without changing the processing code.

The bad-data scenario introduced customer ID 999, which did not exist in
the customer dimension. The relationships test failed and prevented the
report task from running. After removing the bad file and rerunning, the
pipeline recovered and no fact rows with customer ID 999 remained.

A SQL check showed that the bad row had already reached the fact table
before testing failed. Therefore, detecting an error after transformation
does not undo the materialized data. Preventing this requires validation
that blocks the final table's build. dbt build can block downstream models
after upstream test failures, with appropriate dependencies, but keeping
the test on the final fact table still checks that table after it is built.

## Homework additions

I added four analytical models:

- mart_sales_region_month: total revenue by region and month.
- mart_top5_products_per_category: up to five products per category,
  ranked by total revenue across all available months.
- mart_revenue_growth: monthly revenue growth using LAG().
- mart_top_customers: all customers with sales, ranked by total spending.

Revenue and customer spending use SUM(total_amount). The growth model
returns null when a valid previous-calendar-month comparison is
unavailable or the previous month's revenue is zero.

I also added an accepted_values test for non-null product categories,
allowing Accessories, Electronics, and Furniture. A sixth Airflow task,
export_monthly_revenue, saves the monthly/category revenue report to
data/export/monthly_revenue.csv.

## Verification and main lesson

The completed project contains 12 dbt models. Final testing produced
18 passes, one known staging-date warning, and zero errors: 19 tests in
total. The updated Airflow workflow completed all six tasks successfully,
including the CSV export.

The final data covers January through July 2024. Revenue from the fact
table, regional summary, and complete customer-spending table reconciled
to 796,900,000. The CSV preview confirmed the columns ym, category, and
revenue and matched the report values.

The main lesson is that automation makes processing repeatable, while
the placement and severity of validation determine when bad data is
detected and which later tasks are stopped.

## Documentation consulted

- [dbt SQL models](https://docs.getdbt.com/docs/build/sql-models)
- [dbt build](https://docs.getdbt.com/reference/commands/build?version=1.12)
- [dbt test severity](https://docs.getdbt.com/reference/resource-configs/severity?version=1.12)
