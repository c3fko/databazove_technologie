SELECT DISTINCT
    CAST(TO_CHAR(rated_at, 'YYYYMMDD') AS INT) AS date_id,
    CAST(rated_at AS DATE) AS rated_at,
    EXTRACT(DAY FROM rated_at)::INT AS day,
    EXTRACT(MONTH FROM rated_at)::INT AS month,
    EXTRACT(YEAR FROM rated_at)::INT AS year,
    EXTRACT(DOW FROM rated_at)::INT AS day_of_week,
    TO_CHAR(rated_at, 'Day') AS day_name,
    EXTRACT(WEEK FROM rated_at)::INT AS week,
    TO_CHAR(rated_at, 'Month') AS month_name,
    EXTRACT(QUARTER FROM rated_at)::INT AS quarter
FROM {{ ref('stg_ratings') }}
WHERE rated_at IS NOT NULL