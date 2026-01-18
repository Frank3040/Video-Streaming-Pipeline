{{ config(materialized='table') }}

-- content dimension

WITH genres_aggregated AS (
    SELECT 
        content_id,
        STRING_AGG(genre, ', ' ORDER BY genre) AS genres
    FROM raw.content_genres
    GROUP BY content_id
),

episodes_aggregated AS (
    SELECT 
        content_id,
        SUM(episode_count) AS total_episodes
    FROM raw.series_episodes
    GROUP BY content_id
)

SELECT 
    c.content_id,
    c.title,
    c.type,
    c.rating,
    c.production_budget,
    
    -- Movie Details (Null for Series)
    m.duration_minutes AS movie_duration_minutes,
    m.release_year AS movie_release_year,
    
    -- Series Details (Null for Movies)
    s.seasons,
    s.avg_episode_duration,
    ea.total_episodes,
    
    -- Common attributes handled via Logic or Coalesce
    COALESCE(g.genres, 'Unknown') AS genres,
    COALESCE(m.views_count, s.total_views, 0) AS total_lifetime_views

FROM raw.content c
LEFT JOIN raw.movie_details m 
    ON c.content_id = m.content_id
LEFT JOIN raw.series_details s 
    ON c.content_id = s.content_id
LEFT JOIN genres_aggregated g 
    ON c.content_id = g.content_id
LEFT JOIN episodes_aggregated ea 
    ON c.content_id = ea.content_id