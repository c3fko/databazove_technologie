SELECT
    customerid            AS customer_id,
    TRIM(customername)    AS customer_name,
    TRIM(contactname)     AS contact_name,
    TRIM(address)         AS address,
    TRIM(city)            AS city,
    TRIM(postalcode)      AS postal_code,
    TRIM(country)         AS country
FROM {{ source('bronze', 'customers') }}