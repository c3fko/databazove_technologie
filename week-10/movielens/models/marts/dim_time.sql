SELECT DISTINCT
    CAST(TO_CHAR(rated_at, 'HH24MISS') AS INT) AS time_id,
    CAST(rated_at AS TIME) AS rated_time,
    EXTRACT(HOUR FROM rated_at)::INT AS hour,
    EXTRACT(MINUTE FROM rated_at)::INT AS minute,
    EXTRACT(SECOND FROM rated_at)::INT AS second,
    CASE 
        WHEN EXTRACT(HOUR FROM rated_at) < 12 THEN 'am'
        ELSE 'pm'
    END AS time_of_day
FROM {{ ref('stg_ratings') }}
WHERE rated_at IS NOT NULL