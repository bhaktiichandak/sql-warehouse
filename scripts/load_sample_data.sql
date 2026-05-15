-- Load CSVs into bronze tables
SET NOCOUNT ON;

BULK INSERT bronze.crm_cust_info
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

BULK INSERT bronze.crm_prd_info
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

BULK INSERT bronze.crm_sales_details
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

BULK INSERT bronze.erp_cust_az12
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

BULK INSERT bronze.erp_loc_a101
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

BULK INSERT bronze.erp_px_cat_g1v2
FROM 'c:\Users\bhakt\OneDrive\Desktop\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);

-- Transform from bronze to silver
INSERT INTO silver.crm_cust_info (cst_id, cst_key, cst_firstname, cst_lastname, cst_marital_status, cst_gndr, cst_create_date)
SELECT
    cst_id,
    cst_key,
    LTRIM(RTRIM(cst_firstname)),
    LTRIM(RTRIM(cst_lastname)),
    LTRIM(RTRIM(cst_marital_status)),
    CASE
        WHEN LOWER(LTRIM(RTRIM(cst_gndr))) IN ('m','male') THEN 'M'
        WHEN LOWER(LTRIM(RTRIM(cst_gndr))) IN ('f','female') THEN 'F'
        ELSE LTRIM(RTRIM(cst_gndr))
    END,
    TRY_CONVERT(date, cst_create_date)
FROM bronze.crm_cust_info;

INSERT INTO silver.crm_prd_info (prd_id, cat_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
SELECT
    prd_id,
    NULL AS cat_id,
    LTRIM(RTRIM(prd_key)) AS prd_key,
    LTRIM(RTRIM(prd_nm)) AS prd_nm,
    NULLIF(prd_cost, '') AS prd_cost,
    LTRIM(RTRIM(prd_line)) AS prd_line,
    TRY_CONVERT(date, prd_start_dt) AS prd_start_dt,
    TRY_CONVERT(date, prd_end_dt) AS prd_end_dt
FROM bronze.crm_prd_info;

INSERT INTO silver.crm_sales_details (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt, sls_sales, sls_quantity, sls_price)
SELECT
    LTRIM(RTRIM(sls_ord_num)) AS sls_ord_num,
    LTRIM(RTRIM(sls_prd_key)) AS sls_prd_key,
    sls_cust_id,
    TRY_CONVERT(date, CONVERT(varchar(8), sls_order_dt), 112),
    TRY_CONVERT(date, CONVERT(varchar(8), sls_ship_dt), 112),
    TRY_CONVERT(date, CONVERT(varchar(8), sls_due_dt), 112),
    sls_sales,
    sls_quantity,
    sls_price
FROM bronze.crm_sales_details;

INSERT INTO silver.erp_cust_az12 (cid, bdate, gen)
SELECT
    cid,
    TRY_CONVERT(date, bdate),
    LTRIM(RTRIM(gen))
FROM bronze.erp_cust_az12;

INSERT INTO silver.erp_loc_a101 (cid, cntry)
SELECT
    cid,
    LTRIM(RTRIM(cntry))
FROM bronze.erp_loc_a101;

INSERT INTO silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
SELECT
    id,
    cat,
    subcat,
    maintenance
FROM bronze.erp_px_cat_g1v2;

PRINT 'LOAD_COMPLETE';
