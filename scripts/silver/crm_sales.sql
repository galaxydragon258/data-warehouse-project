
INSERT INTO Silver.crm_sales_details(
sls_ord_num,
sls_prd_key,
sls_cust_id,
sls_order_dt,
sls_ship_dt,
sls_due_dt,
sls_sales,
sls_quantity
sls_price
)

SELECT 
sls_ord_num,
sls_prd_key,
sls_cust_id,
CASE 
	WHEN sls_order_dt  <= 0 
	OR len(sls_order_dt) <> 8
	OR sls_order_dt IS NULL
	THEN NULL
ELSE CAST(CAST(sls_order_dt AS nvarchar)AS DATE) 
END sls_order_dt,
CASE 
	WHEN sls_ship_dt  <= 0 
	OR len(sls_ship_dt) <> 8
	OR sls_ship_dt IS NULL
	THEN NULL
ELSE CAST(CAST(sls_ship_dt AS nvarchar)AS DATE) 
END sls_ship_dt,
CASE 
	WHEN sls_due_dt  <= 0 
	OR len(sls_due_dt) <> 8
	OR sls_due_dt IS NULL
	THEN NULL
ELSE CAST(CAST(sls_due_dt AS nvarchar)AS DATE) 
END sls_due_dt,
sls_quantity,
CASE 
        WHEN sls_sales IS NULL OR sls_sales  <=0 OR sls_sales != sls_quantity * ABS(sls_price)
            THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,
    CASE
        WHEN sls_price IS NULL OR sls_price <= 0
            THEN sls_sales  / NULLIF(sls_quantity,0)
        ELSE sls_price
    END sls_price
FROM Bronze.crm_sales_details 
WHERE sls_sales = sls_price * sls_quantity




