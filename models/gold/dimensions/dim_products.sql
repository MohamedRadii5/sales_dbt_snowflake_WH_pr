SELECT 
ROW_NUMBER() OVER (ORDER BY prd_id) AS product_key,
pi.prd_id AS product_id,
pi.prd_key AS product_number,
pi.prd_nm AS product_name,
pi.cat_id AS Category_id,
pc.CAT AS category,
pc.SUBCAT AS subcategory,
pc.MAINTENANCE AS maintenance,
pi.prd_cost AS cost,
pi.prd_line AS product_line,
pi.prd_start_dt AS Start_date
FROM {{ ref('stg_CRM_PRD_INFO') }} pi
LEFT JOIN {{ ref('stg_ERP_PX_CAT_G1V2') }} pc
ON pi.cat_id = pc.ID
WHERE pi.prd_end_dt IS NULL

