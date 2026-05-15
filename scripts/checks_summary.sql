SET NOCOUNT ON;
-- 1. Duplicate customer IDs
SELECT 'dup_cst_id' AS check_name, COUNT(*) AS cnt FROM (
    SELECT cst_id FROM silver.crm_cust_info GROUP BY cst_id HAVING COUNT(*) > 1
) t;

-- 2. NULL customer IDs
SELECT 'null_cst_id' AS check_name, COUNT(*) AS cnt FROM silver.crm_cust_info WHERE cst_id IS NULL;

-- 3. cst_key with leading/trailing spaces
SELECT 'cst_key_trim_issues' AS check_name, COUNT(*) AS cnt FROM silver.crm_cust_info WHERE cst_key <> LTRIM(RTRIM(cst_key));

-- 4. Duplicate product IDs
SELECT 'dup_prd_id' AS check_name, COUNT(*) AS cnt FROM (
    SELECT prd_id FROM silver.crm_prd_info GROUP BY prd_id HAVING COUNT(*) > 1
) t;

-- 5. prd_cost null or negative
SELECT 'prd_cost_null_or_neg' AS check_name, COUNT(*) AS cnt FROM silver.crm_prd_info WHERE prd_cost IS NULL OR prd_cost < 0;

-- 6. prd_end_dt < prd_start_dt
SELECT 'prd_invalid_date_order' AS check_name, COUNT(*) AS cnt FROM silver.crm_prd_info WHERE prd_end_dt IS NOT NULL AND prd_end_dt < prd_start_dt;

-- 7. Sales invalid date formats in bronze (as per test)
SELECT 'bronze_invalid_sls_due_dt' AS check_name, COUNT(*) AS cnt FROM bronze.crm_sales_details WHERE sls_due_dt <= 0 OR LEN(CONVERT(VARCHAR(20), sls_due_dt)) != 8 OR sls_due_dt > 20500101 OR sls_due_dt < 19000101;

-- 8. Sales order > ship or order > due
SELECT 'sales_order_after_ship_or_due' AS check_name, COUNT(*) AS cnt FROM silver.crm_sales_details WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt;

-- 9. Sales consistency (sales != quantity*price or nulls or <=0)
SELECT 'sales_mismatch' AS check_name, COUNT(*) AS cnt FROM silver.crm_sales_details WHERE sls_sales != sls_quantity * sls_price OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0;

-- 10. ERP CUST birthdate out-of-range
SELECT 'erp_cust_bdate_out_of_range' AS check_name, COUNT(*) AS cnt FROM silver.erp_cust_az12 WHERE bdate < '1924-01-01' OR bdate > GETDATE();

-- 11. ERP px_cat maintenance values (not Yes/No)
SELECT 'px_cat_maintenance_nonstandard' AS check_name, COUNT(*) AS cnt FROM silver.erp_px_cat_g1v2 WHERE LOWER(maintenance) NOT IN ('yes','no');
