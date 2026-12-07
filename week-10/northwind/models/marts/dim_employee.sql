SELECT 
    employee_id, 
    first_name, 
    last_name
FROM {{ ref('stg_employees') }}