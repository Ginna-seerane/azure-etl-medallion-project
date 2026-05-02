# Medallion Architecture on Azure

## Bronze Layer
- External table: `bronze_sales`
- Raw CSV in ADLS
- No transformations

## Silver Layer  
- View: `silver_sales`
- NULL handling (sale_amount = '' → 0)
- Type casting (dates, decimals)
- String trimming

## Gold Layer (Kimball Star Schema)
- `gold_dim_product`: Product dimension (5 rows)
- `gold_dim_store`: Store dimension (3 rows)
- `gold_fact_daily_sales`: Daily sales fact (10 rows)

## Sample Business Query
[Join across fact + dimensions for revenue by category/region]