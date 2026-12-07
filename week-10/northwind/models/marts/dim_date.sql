SELECT DISTINCT
    TO_CHAR(order_date, 'YYYYMMDD')::INT AS date_id,
    order_date::DATE AS full_date,
    EXTRACT(DAY FROM order_date)::INT AS day,
    TRIM(TO_CHAR(order_date, 'Day')) AS day_of_week,
    EXTRACT(WEEK FROM order_date)::INT AS week,
    EXTRACT(MONTH FROM order_date)::INT AS month,
    TRIM(TO_CHAR(order_date, 'Month')) AS month_name,
    EXTRACT(QUARTER FROM order_date)::INT AS quarter,
    ('Q' || EXTRACT(QUARTER FROM order_date)::INT)::VARCHAR AS quarter_label,
    EXTRACT(YEAR FROM order_date)::INT AS year
FROM {{ ref('stg_orders') }}
WHERE order_date IS NOT NULL