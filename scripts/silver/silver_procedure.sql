CREATE PROCEDURE Silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @rows bigint;

    -- Refuse an empty source to protect the existing Silver snapshot.
    IF NOT EXISTS (SELECT 1 FROM Bronze.crm_cust_info)
       OR NOT EXISTS (SELECT 1 FROM Bronze.crm_prd_info)
       OR NOT EXISTS (SELECT 1 FROM Bronze.crm_sales_details)
       OR NOT EXISTS (SELECT 1 FROM Bronze.erp_CUST_AZ12)
       OR NOT EXISTS (SELECT 1 FROM Bronze.erp_LOC_A101)
       OR NOT EXISTS (SELECT 1 FROM Bronze.erp_PX_CAT_G1V2)
        THROW 50001, 'A Bronze source is empty. Silver load cancelled.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        PRINT 'Starting Silver load';

        TRUNCATE TABLE Silver.crm_cust_info;
        ;WITH ranked AS (
            SELECT *, ROW_NUMBER() OVER (
                PARTITION BY cst_id ORDER BY cst_create_date DESC, cst_key DESC
            ) AS rn
            FROM Bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        )
        INSERT INTO Silver.crm_cust_info
            (cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date,dwh_create_date)
        SELECT cst_id, TRIM(cst_key), TRIM(cst_firstname), TRIM(cst_lastname),
            CASE UPPER(TRIM(cst_marital_status)) WHEN 'M' THEN 'Married' WHEN 'S' THEN 'Single' ELSE NULLIF(TRIM(cst_marital_status),'') END,
            CASE UPPER(TRIM(cst_gndr)) WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE NULLIF(TRIM(cst_gndr),'') END,
            cst_create_date, SYSDATETIME()
        FROM ranked WHERE rn=1;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.crm_cust_info loaded: ', @rows, ' rows');

        TRUNCATE TABLE Silver.crm_prd_info;
        INSERT INTO Silver.crm_prd_info
            (prd_id,prd_key,cat_key,prod_key,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_dt,dwh_create_date)
        SELECT prd_id,TRIM(prd_key),
            REPLACE(SUBSTRING(TRIM(prd_key),1,5),'-','_'),
            SUBSTRING(TRIM(prd_key),7,50),TRIM(prd_nm),prd_cost,
            CASE UPPER(TRIM(prd_line)) WHEN 'M' THEN 'Mountain' WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales' WHEN 'T' THEN 'Touring' ELSE NULLIF(TRIM(prd_line),'') END,
            prd_start_dt,prd_end_dt,SYSDATETIME()
        FROM Bronze.crm_prd_info;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.crm_prd_info loaded: ', @rows, ' rows');

        TRUNCATE TABLE Silver.crm_sales_details;
        INSERT INTO Silver.crm_sales_details
            (sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,sls_sales,sls_quantity,sls_price,dwh_create_date)
        SELECT TRIM(sls_ord_num),TRIM(sls_prd_key),sls_cust_id,
            CASE WHEN LEN(CONVERT(varchar(12),sls_order_dt))=8 THEN TRY_CONVERT(date,CONVERT(varchar(12),sls_order_dt),112) END,
            CASE WHEN LEN(CONVERT(varchar(12),sls_ship_dt))=8 THEN TRY_CONVERT(date,CONVERT(varchar(12),sls_ship_dt),112) END,
            CASE WHEN LEN(CONVERT(varchar(12),sls_due_dt))=8 THEN TRY_CONVERT(date,CONVERT(varchar(12),sls_due_dt),112) END,
            sls_sales,sls_quantity,sls_price,SYSDATETIME()
        FROM Bronze.crm_sales_details;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.crm_sales_details loaded: ', @rows, ' rows');

        TRUNCATE TABLE Silver.erp_CUST_AZ12;
        INSERT INTO Silver.erp_CUST_AZ12 (CID,BDATE,GEN,dwh_create_date)
        SELECT CASE WHEN UPPER(LEFT(TRIM(CID),3))='NAS' THEN SUBSTRING(TRIM(CID),4,50) ELSE TRIM(CID) END,
            BDATE,CASE UPPER(TRIM(GEN)) WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE NULLIF(TRIM(GEN),'') END,
            SYSDATETIME()
        FROM Bronze.erp_CUST_AZ12;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.erp_CUST_AZ12 loaded: ', @rows, ' rows');

        TRUNCATE TABLE Silver.erp_LOC_A101;
        INSERT INTO Silver.erp_LOC_A101 (CID,CNTRY,dwh_create_date)
        SELECT REPLACE(TRIM(CID),'-',''),
            CASE UPPER(TRIM(CNTRY)) WHEN 'US' THEN 'United States' WHEN 'USA' THEN 'United States'
                WHEN 'DE' THEN 'Germany' ELSE NULLIF(TRIM(CNTRY),'') END,
            SYSDATETIME()
        FROM Bronze.erp_LOC_A101;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.erp_LOC_A101 loaded: ', @rows, ' rows');

        TRUNCATE TABLE Silver.erp_PX_CAT_G1V2;
        INSERT INTO Silver.erp_PX_CAT_G1V2 (ID,CAT,SUBCAT,MAINTENANCE,dwh_create_date)
        SELECT TRIM(ID),TRIM(CAT),TRIM(SUBCAT),TRIM(MAINTENANCE),SYSDATETIME()
        FROM Bronze.erp_PX_CAT_G1V2;
        SET @rows=@@ROWCOUNT;
        PRINT CONCAT('Silver.erp_PX_CAT_G1V2 loaded: ', @rows, ' rows');

        COMMIT TRANSACTION;
        PRINT 'Silver load completed and committed';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        PRINT CONCAT('Silver load failed: ', ERROR_MESSAGE());
        THROW;
    END CATCH
END;
