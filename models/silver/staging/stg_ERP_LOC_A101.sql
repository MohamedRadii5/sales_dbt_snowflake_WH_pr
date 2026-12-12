Select 
REPLACE(cid, '-', '') AS cid,
CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
			WHEN TRIM(cntry) IN ('USA','US') THEN 'United States'
			WHEN TRIM(cntry) = ' ' OR cntry IS NULL THEN 'n/a'
			ELSE TRIM(cntry)
END AS cntry    -- Normmalize and Handle missing or blanck country codes
From {{ source('bronze', 'ERP_LOC_A101') }}