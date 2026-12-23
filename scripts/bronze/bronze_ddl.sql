/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
 1.This query used Full load using bulk load and truncate to empty the table before populating the table
 2.For debugging purposes added a try and catch to provide information about the error and the error number.
 3.Added datediff to provide the latency of the full load
 4.Added Procedure Function " Bronze.load_bronze" To execute the bronze layer

 Example usage:
  EXEC Bronze.load_bronze
 ********

===============================================================================
*/

CREATE OR ALTER PROCEDURE Bronze.load_bronze AS
BEGIN
	BEGIN TRY

		DECLARE @start_date DATETIME, @end_date DATETIME;

		PRINT '===========================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '===========================================================';

		PRINT '-----------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '-----------------------------------------------------------';

		PRINT '===========================================================';

		SET @start_date = GETDATE();

		PRINT '>> Truncating Table: bronze.crm_cust_info';
		TRUNCATE TABLE Bronze.crm_cust_info;


		PRINT '>> Inserting Data Into: bronze.crm_cust_info';
		BULK INSERT Bronze.crm_cust_info
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		PRINT '>> Successfully Inserted: bronze.crm_cust_info';
		PRINT '===========================================================';

		PRINT '===========================================================';
		PRINT '>> Truncating Table: bronze.crm_prd_info';
		TRUNCATE TABLE Bronze.crm_prd_info;

		PRINT '>> Inserting Data Into: bronze.crm_prd_info';
		BULK INSERT Bronze.crm_prd_info
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		PRINT '>> Successfully Inserted: bronze.crm_prd_info';
		PRINT '===========================================================';

		PRINT '===========================================================';
		PRINT '>> Truncating Table: bronze.crm_sales_details';
		TRUNCATE TABLE Bronze.crm_sales_details;

		PRINT '>> Inserting Data Into: bronze.crm_sales_details';
		BULK INSERT Bronze.crm_sales_details
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		PRINT '>> Successfully Inserted: bronze.crm_sales_details';
		PRINT '===========================================================';

		PRINT '-----------------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '-----------------------------------------------------------';

		PRINT '===========================================================';
		PRINT '>> Truncating Table: bronze.erp_CUST_AZ12';
		TRUNCATE TABLE Bronze.erp_CUST_AZ12;

		PRINT '>> Inserting Data Into: bronze.erp_CUST_AZ12';
		BULK INSERT Bronze.erp_CUST_AZ12
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		PRINT '>> Successfully Inserted: bronze.erp_CUST_AZ12';
		PRINT '===========================================================';

		PRINT '===========================================================';
		PRINT '>> Truncating Table: bronze.erp_LOC_A101';
		TRUNCATE TABLE Bronze.erp_LOC_A101;

		PRINT '>> Inserting Data Into: bronze.erp_LOC_A101';
		BULK INSERT Bronze.erp_LOC_A101
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		PRINT '>> Successfully Inserted: bronze.erp_LOC_A101';
		PRINT '===========================================================';

		PRINT '===========================================================';
		PRINT '>> Truncating Table: bronze.erp_PX_CAT_G1V2';
		TRUNCATE TABLE Bronze.erp_PX_CAT_G1V2;

		PRINT '>> Inserting Data Into: bronze.erp_PX_CAT_G1V2';
		BULK INSERT Bronze.erp_PX_CAT_G1V2
		FROM 'C:\Users\galax\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);

		SET @end_date = GETDATE();
	END TRY
		BEGIN CATCH
		PRINT 'ERROR OCCURED DURING THE EXECUTION'
		PRINT 'ERROR:' + ERROR_MESSAGE();
		PRINT 'ERROR NUMBER : ' + CAST(ERROR_NUMBER() AS NVARCHAR)
	END CATCH
		PRINT '>> Successfully Inserted: bronze.erp_PX_CAT_G1V2';
		PRINT '===========================================================';

		PRINT '===========================================================';
		PRINT 'Bronze Layer Loaded Successfully';
		PRINT '===========================================================';
		PRINT '>> LOAD DURATION: ' + CAST(DATEDIFF(millisecond, @start_date, @end_date) AS NVARCHAR) +  'milliseconds'

END;
GO
