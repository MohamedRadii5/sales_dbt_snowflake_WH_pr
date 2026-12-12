SELECT 
			cst_id,
			cst_key,
			TRIM(cst_firstname) as cst_firstname,
			TRIM(cst_lastname)as cst_lastname,
    CASE	WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single'
			WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
			ELSE 'n/a' -- Normalize material statues values to readable format.
    END cst_material_status,
    CASE	WHEN UPPER(TRIM(csst_gndr)) = 'F' THEN 'Female'
			WHEN UPPER(TRIM(csst_gndr)) = 'M' THEN 'Male'
			ELSE 'n/a' -- Normalize gender values to readable format.
    END csst_gndr,
			cst_create_date
FROM
			(SELECT 
			*,
			ROW_NUMBER() OVER ( PARTITION BY cst_id ORDER BY cst_create_date DESC ) AS flag_last
			FROM {{ source('bronze', 'CRM_CUST_INFO') }}
			WHERE cst_id IS NOT NULL ) t
WHERE flag_last = 1