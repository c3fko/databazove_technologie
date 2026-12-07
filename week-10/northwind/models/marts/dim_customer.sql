SELECT 
    customer_id, 
    customer_name, 
    country AS country_name, 
    city AS city_name, 
    postal_code, 
    address AS address_name
FROM {{ ref('stg_customers') }}