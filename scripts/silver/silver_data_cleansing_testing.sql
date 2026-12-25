/*
===============================================================================
Silver.crm_cust_info — CTE Cleaning & Testing
===============================================================================
What this script does:
  1. Removes duplicate cst_id rows (keeps only the latest cst_create_date).
  2. Filters out NULL cst_id rows (e.g., PO25) so they don't enter Silver.
  3. Trims extra spaces from first and last names.
  4. Standardizes codes:
       - Marital Status: 'S' -> 'Single', 'M' -> 'Married', else 'n/a'
       - Gender:         'F' -> 'Female', 'M' -> 'Male', else 'n/a'
  5. Inserts clean rows into Silver.crm_cust_info (Bronze stays untouched).
===============================================================================
*/

-- Step 1: Check for NULL IDs and duplicate rows before loading
WITH ranked_customers AS (
    SELECT
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id
            ORDER BY cst_create_date DESC
        ) AS flag_last
    FROM Bronze.crm_cust_info
)
SELECT *
FROM ranked_customers
WHERE cst_id IS NULL
   OR flag_last <> 1;

-- Step 2: Clean and load data into Silver
WITH ranked_customers AS (
    SELECT
        cst_id,
        cst_key,
        TRIM(cst_firstname) AS cst_firstname,
        TRIM(cst_lastname)  AS cst_lastname,
        CASE UPPER(TRIM(cst_marital_status))
            WHEN 'S' THEN 'Single'
            WHEN 'M' THEN 'Married'
            ELSE 'n/a'
        END AS cst_marital_status,
        CASE UPPER(TRIM(cst_gndr))
            WHEN 'F' THEN 'Female'
            WHEN 'M' THEN 'Male'
            ELSE 'n/a'
        END AS cst_gndr,
        cst_create_date,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id
            ORDER BY cst_create_date DESC
        ) AS flag_last
    FROM Bronze.crm_cust_info
    WHERE cst_id IS NOT NULL
)
INSERT INTO Silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
)
SELECT
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
FROM ranked_customers
WHERE flag_last = 1;

-- Step 3: Quick checks after loading
-- Should return 0 (no NULL IDs)
SELECT COUNT(*) AS null_id_count
FROM Silver.crm_cust_info
WHERE cst_id IS NULL;

-- Should return 0 rows (no duplicates)
SELECT cst_id, COUNT(*) AS dup_count
FROM Silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;
