SELECT
    d.year,
    d.month,
    d.month_name,
    SUM(f.quantity * f.price) AS total_revenue,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_date') }} d ON d.date_id = f.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month