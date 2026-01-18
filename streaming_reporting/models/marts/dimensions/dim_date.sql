{{ config(materialized='table') }}

-- date dimension

WITH date_series AS (
    SELECT generate_series(
        '2010-01-01'::date, 
        '2030-12-31'::date, 
        '1 day'::interval
    )::date AS date_day
)

SELECT
    to_char(date_day, 'YYYYMMDD')::int AS date_id,
    date_day,
    extract(year FROM date_day)::int AS year,
    extract(quarter FROM date_day)::int AS quarter,
    extract(month FROM date_day)::int AS month,
    trim(to_char(date_day, 'Month')) AS month_name,
    extract(day FROM date_day)::int AS day_of_month,
    extract(isodow FROM date_day)::int AS day_of_week_iso, -- 1=Monday, 7=Sunday
    trim(to_char(date_day, 'Day')) AS day_name,
    extract(week FROM date_day)::int AS week_of_year,
    CASE 
        WHEN extract(isodow FROM date_day) IN (6, 7) THEN true 
        ELSE false 
    END AS is_weekend
FROM date_series
