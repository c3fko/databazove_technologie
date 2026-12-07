SELECT
    employeeid            AS employee_id,
    TRIM(lastname)        AS last_name,
    TRIM(firstname)       AS first_name,
    birthdate             AS birth_date
FROM {{ source('bronze', 'employees') }}