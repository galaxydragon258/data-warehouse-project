/*
    Creating DDL Script for the Silver Layer
    This query first checks if the table exists; if it does, it drops the table then creates a new one.
    1. Added metadata on each table for debugging purposes
*/

-- Clean up any existing cm_, cmm_, or crm_ variants before recreating with crm_
IF OBJECT_ID('Silver.cm_cust_info', 'U') IS NOT NULL
    DROP TABLE Silver.cm_cust_info;
IF OBJECT_ID('Silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE Silver.crm_cust_info;
GO

CREATE TABLE Silver.crm_cust_info (
    cst_id             INT          ,
    cst_key            NVARCHAR (50),
    cst_firstname      NVARCHAR (50),
    cst_lastname       NVARCHAR (50),
    cst_marital_status NVARCHAR (50),
    cst_gndr           NVARCHAR (50),
    cst_create_date    DATE         ,
    dwh_create_date    DATETIME2     DEFAULT GETDATE()
);
GO

IF OBJECT_ID('Silver.cm_prd_info', 'U') IS NOT NULL
    DROP TABLE Silver.cm_prd_info;
IF OBJECT_ID('Silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE Silver.crm_prd_info;
GO

IF OBJECT_ID('Silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE Silver.crm_prd_info;
GO

CREATE TABLE Silver.crm_prd_info (
    prd_id          INT          ,
    prd_key         NVARCHAR (50),
    cat_key         NVARCHAR (50),
    prod_key        NVARCHAR(50),
    prd_nm          NVARCHAR (50),
    prd_cost        INT          ,
    prd_line        NVARCHAR (50),
    prd_start_dt    DATE         ,
    prd_end_dt      DATE         ,
    dwh_create_date DATETIME2     DEFAULT GETDATE()
);
GO

IF OBJECT_ID('Silver.cm_sales_details', 'U') IS NOT NULL
    DROP TABLE Silver.cm_sales_details;
IF OBJECT_ID('Silver.cmm_sales_details', 'U') IS NOT NULL
    DROP TABLE Silver.cmm_sales_details;
IF OBJECT_ID('Silver.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE Silver.crm_sales_details;
GO

CREATE TABLE Silver.crm_sales_details (
    sls_ord_num     NVARCHAR (50),
    sls_prd_key     NVARCHAR (50),
    sls_cust_id     INT          ,
    sls_order_dt    INT          ,
    sls_ship_dt     INT          ,
    sls_due_dt      INT          ,
    sls_sales       INT          ,
    sls_quantity    INT          ,
    sls_price       INT          ,
    dwh_create_date DATETIME2     DEFAULT GETDATE()
);
GO

IF OBJECT_ID('Silver.erp_CUST_AZ12', 'U') IS NOT NULL
    DROP TABLE Silver.erp_CUST_AZ12;
GO

CREATE TABLE Silver.erp_CUST_AZ12 (
    CID             NVARCHAR (50),
    BDATE           DATE         ,
    GEN             NVARCHAR (50),
    dwh_create_date DATETIME2     DEFAULT GETDATE()
);
GO

IF OBJECT_ID('Silver.erp_LOC_A101', 'U') IS NOT NULL
    DROP TABLE Silver.erp_LOC_A101;
GO

CREATE TABLE Silver.erp_LOC_A101 (
    CID             NVARCHAR (50),
    CNTRY           NVARCHAR (50),
    dwh_create_date DATETIME2     DEFAULT GETDATE()
);
GO

IF OBJECT_ID('Silver.erp_PX_CAT_G1V2', 'U') IS NOT NULL
    DROP TABLE Silver.erp_PX_CAT_G1V2;
GO

CREATE TABLE Silver.erp_PX_CAT_G1V2 (
    ID              NVARCHAR (50),
    CAT             NVARCHAR (50),
    SUBCAT          NVARCHAR (50),
    MAINTENANCE     NVARCHAR (50),
    dwh_create_date DATETIME2     DEFAULT GETDATE()
);
GO
