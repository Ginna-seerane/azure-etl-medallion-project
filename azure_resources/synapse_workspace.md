# Azure Synapse Workspace: synapse-medallion

- **Region**: South Africa North
- **Serverless SQL**: Used for all transformations
- **Database**: MedallionDB
- **External Data Source**: saleslake (points to stsalegina123)
- **Objects created**:
  - bronze_sales (external table)
  - silver_sales (view - cleaned data)
  - gold_dim_product, gold_dim_store (views)
  - gold_fact_daily_sales (view)