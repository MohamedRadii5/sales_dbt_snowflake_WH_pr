SELECT 
	prd_id,
	Replace(SUBSTRING(prd_key, 1, 5), '-', '_') As cat_id , -- Extract category ID
	SUBSTRING(prd_key, 7, len(prd_key)) As prd_key, -- Extract product key
	prd_nm,
	COALESCE(prd_cost,0) AS prd_cost,
	CASE  UPPER(TRIM(prd_line)) 
				WHEN 'M' THEN 'Mountain'
				WHEN 'R' THEN 'Road'
				WHEN 'S' THEN 'Other Sales'
				WHEN 'T' THEN 'Touring'
				ELSE 'n/a'
	END AS prd_line, -- Map product line codes to descriptive values
	prd_start_dt,
    DATEADD(DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt -- Calculate end data as one day before the next start date
From {{ source('bronze', 'CRM_PRD_INFO') }}