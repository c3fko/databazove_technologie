SELECT
    p.product_name,
    p.category_name,
    SUM(f.quantity) AS total_quantity_sold,
    SUM(f.quantity * f.price) AS total_revenue
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_product') }} p ON p.product_id = f.product_id
GROUP BY p.product_name, p.category_name
ORDER BY total_revenue DESC
LIMIT 10