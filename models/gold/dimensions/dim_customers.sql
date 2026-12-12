SELECT  
	ROW_NUMBER() OVER(ORDER BY cst_id) AS customer_key,
	ci.cst_id AS customer_id,
    ci.cst_key AS customer_number ,
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,
    co.cntry AS country,
    ci.cst_material_status AS marital_status,
    CASE WHEN ci.csst_gndr != 'n/a' THEN ci.csst_gndr      --CRM is the master
         ELSE COALESCE(ca.gen, 'n/a' )
    END AS gender,
    ca.bdate AS birth_date,
    ci.cst_create_date AS create_date		
FROM {{ ref('stg_CRM_CUST_INFO') }} ci
LEFT JOIN {{ ref('stg_ERP_CUST_AZ12') }} ca
ON ci.cst_key = ca.cid
LEFT JOIN {{ ref('stg_ERP_LOC_A101') }} co
ON ci.cst_key = co.cid