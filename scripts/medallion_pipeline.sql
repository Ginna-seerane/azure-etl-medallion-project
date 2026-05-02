USE MedallionDB;
GO

-- ============================================
-- SILVER LAYER (Cleaned Data)
-- ============================================
DROP VIEW IF EXISTS silver_sales;
GO

CREATE VIEW silver_sales
AS
SELECT 
    TRIM(trans_id) AS transaction_id,
    TRIM(prod_code) AS product_code,
    TRIM(store_code) AS store_code,
    CASE 
        WHEN TRIM(sale_amount) = '' OR sale_amount IS NULL THEN 0
        ELSE CAST(sale_amount AS DECIMAL(10,2))
    END AS sale_amount,
    TRY_CAST(sale_date AS DATE) AS sale_date,
    TRIM(store_name) AS store_name,
    TRIM(region) AS region
FROM bronze_sales
WHERE trans_id IS NOT NULL;
GO

-- Verify Silver
SELECT 'Silver Layer:' AS Layer, COUNT(*) AS Rows FROM silver_sales;
GO


-- ============================================
-- GOLD LAYER (Star Schema)
-- ============================================

-- STEP 1: Create Product Dimension
DROP VIEW IF EXISTS gold_dim_product;
GO

CREATE VIEW gold_dim_product
AS
SELECT 
    prod_code AS product_id,
    prod_name AS product_name,
    category,
    CAST(unit_price AS DECIMAL(10,2)) AS unit_price
FROM 
    OPENROWSET(
        BULK 'https://stsalegina123.dfs.core.windows.net/bronze/products_raw.csv',
        FORMAT = 'CSV',
        PARSER_VERSION = '2.0',
        HEADER_ROW = TRUE
    ) AS products;
GO


-- STEP 2: Create Store Dimension
DROP VIEW IF EXISTS gold_dim_store;
GO

CREATE VIEW gold_dim_store
AS
SELECT 
    store_code AS store_id,
    store_name,
    region,
    city
FROM 
    OPENROWSET(
        BULK 'https://stsalegina123.dfs.core.windows.net/bronze/stores_raw.csv',
        FORMAT = 'CSV',
        PARSER_VERSION = '2.0',
        HEADER_ROW = TRUE
    ) AS stores;
GO

-- STEP 3: Test Dimensions
SELECT 'Products:' AS Type, COUNT(*) AS Count FROM gold_dim_product
UNION ALL
SELECT 'Stores:', COUNT(*) FROM gold_dim_store;
GO

-- STEP 4: Create Fact Table (uses silver_sales)
DROP VIEW IF EXISTS gold_fact_daily_sales;
GO

CREATE VIEW gold_fact_daily_sales
AS
SELECT 
    sale_date,
    product_code,
    store_code,
    COUNT(*) AS transaction_count,
    SUM(sale_amount) AS total_sales,
    CAST(AVG(sale_amount) AS DECIMAL(10,2)) AS avg_sale_value
FROM silver_sales
GROUP BY sale_date, product_code, store_code;
GO

-- STEP 5: Test Fact Table
SELECT 'Fact Table:' AS Type, COUNT(*) AS Count FROM gold_fact_daily_sales;
GO

-- STEP 6: Final Business Query
SELECT 
    p.category,
    s.region,
    SUM(f.total_sales) AS total_revenue,
    SUM(f.transaction_count) AS items_sold
FROM gold_fact_daily_sales f
JOIN gold_dim_product p ON f.product_code = p.product_id
JOIN gold_dim_store s ON f.store_code = s.store_id
GROUP BY p.category, s.region
ORDER BY total_revenue DESC;
GO