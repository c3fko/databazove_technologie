SELECT
    categoryid            AS category_id,
    TRIM(categoryname)    AS category_name,
    TRIM(description)     AS description
FROM {{ source('bronze', 'categories') }}