# Microsoft Purview Configuration

## Data Sources Registered

### 1. Azure Data Lake Storage Gen2
- **Name**: sales-medallion-lake
- **Account**: stsaleslake[yourname].dfs.core.windows.net
- **Containers scanned**: bronze, silver, gold

## Scanning Configuration

### Scan 1: Medallion_Weekly_Scan
- **Schedule**: Every Sunday at 2:00 AM UTC
- **File types**: CSV, PARQUET
- **Classification**: System + custom

### Classification Results
| Container | Schema Detected | Sensitive Columns |
|-----------|----------------|-------------------|
| bronze | sales_raw, products_raw, stores_raw | sale_amount (financial) |
| silver | silver_sales (view) | sale_amount (financial) |
| gold | star_schema views | transaction_count (metric) |

## Lineage Tracking

### Manual Lineage Registration (for interview demo)