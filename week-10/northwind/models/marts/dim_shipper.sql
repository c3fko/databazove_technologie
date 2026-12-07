SELECT 
    shipper_id, 
    shipper_name
FROM {{ ref('stg_shippers') }}