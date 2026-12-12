Select 
ID,
CAT,
SUBCAT,
MAINTENANCE
from {{ source('bronze', 'ERP_PX_CAT_G1V2') }}