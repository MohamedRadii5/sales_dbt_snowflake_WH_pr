SELECT 
		CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID, 4, LEN(CID))    --Remove 'NAS' prefix if present
			ELSE CID
		END AS CID,
		CASE WHEN BDATE > GETDATE() THEN NULL
			ELSE BDATE
		END AS BDATE,   -- Set Futures birthdates to NULL
		CASE WHEN  Upper(TRIM(GEN)) IN ('F','FEMALE') THEN 'FEMALE'
					WHEN  Upper(TRIM(GEN)) IN ('M','MALE') THEN 'MALE'
			ELSE 'N/A'		
		END AS GEN   -- Normalize gender values and Handle unknown cases
FROM {{ source('bronze', 'ERP_CUST_AZ12') }}