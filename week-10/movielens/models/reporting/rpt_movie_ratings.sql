SELECT
    m.movie_id,
    m.title,
    m.release_year,
    m.genre_name,
    COUNT(r.rating) AS total_ratings,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }} r
JOIN {{ ref('dim_movie') }} m ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title, m.release_year, m.genre_name
ORDER BY avg_rating DESC, total_ratings DESC