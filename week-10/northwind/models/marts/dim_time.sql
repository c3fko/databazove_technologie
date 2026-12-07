SELECT DISTINCT
    (EXTRACT(HOUR FROM order_date)::INT * 10000
      + EXTRACT(MINUTE FROM order_date)::INT * 100
      + EXTRACT(SECOND FROM order_date)::INT) AS time_id,
    EXTRACT(HOUR FROM order_date)::INT AS hour,
    TO_CHAR(order_date, 'HH12 AM') AS hour_12,
    EXTRACT(MINUTE FROM order_date)::INT AS minute,
    EXTRACT(SECOND FROM order_date)::INT AS seconds,
    CASE
        WHEN EXTRACT(HOUR FROM order_date) < 6  THEN 'Night'
        WHEN EXTRACT(HOUR FROM order_date) < 12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM order_date) < 18 THEN 'Afternoon'
        ELSE 'Evening'
    END AS part_of_day
FROM {{ ref('stg_orders') }}
WHERE order_date IS NOT NULL