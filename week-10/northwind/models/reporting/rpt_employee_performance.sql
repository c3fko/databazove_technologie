SELECT
    e.first_name || ' ' || e.last_name AS employee_name,
    COUNT(DISTINCT f.order_id) AS total_orders_handled,
    SUM(f.quantity * f.price) AS total_sales_amount
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_employee') }} e ON e.employee_id = f.employee_id
GROUP BY e.first_name, e.last_name
ORDER BY total_sales_amount DESC