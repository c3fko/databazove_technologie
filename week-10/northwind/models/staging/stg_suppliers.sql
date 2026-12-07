SELECT
    supplierid            AS supplier_id,
    TRIM(suppliername)    AS supplier_name,
    TRIM(contactname)     AS contact_name,
    TRIM(address)         AS address,
    TRIM(city)            AS city,
    TRIM(postalcode)      AS postal_code,
    TRIM(country)         AS country,
    TRIM(phone)           AS phone
FROM {{ source('bronze', 'suppliers') }}