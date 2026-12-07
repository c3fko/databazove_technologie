SELECT
    od.order_detail_id,
    od.order_id,
    od.quantity,
    p.price,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT AS date_id,
    o.customer_id,
    o.employee_id,
    o.shipper_id,
    od.product_id,
    (EXTRACT(HOUR FROM o.order_date)::INT * 10000
      + EXTRACT(MINUTE FROM o.order_date)::INT * 100
      + EXTRACT(SECOND FROM o.order_date)::INT) AS time_id
FROM {{ ref('stg_order_details') }} od
JOIN {{ ref('stg_orders') }} o ON o.order_id = od.order_id
JOIN {{ ref('stg_products') }} p ON p.product_id = od.product_id