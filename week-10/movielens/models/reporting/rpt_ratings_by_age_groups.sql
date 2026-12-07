SELECT
    u.age_group,
    COUNT(r.rating) AS total_ratings,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    COUNT(DISTINCT r.user_id) AS active_users_in_group
FROM {{ ref('fact_rating') }} r
JOIN {{ ref('dim_user') }} u ON u.user_id = r.user_id
GROUP BY u.age_group
ORDER BY u.age_group