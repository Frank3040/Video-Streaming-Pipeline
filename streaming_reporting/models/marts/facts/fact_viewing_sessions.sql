{{ config(materialized='table') }}

SELECT
    vs.session_id,

    -- Foreign Keys
    vs.user_id,
    vs.content_id,
    to_char(vs.watch_date, 'YYYYMMDD')::int AS watch_date_id,

    -- Engagement Metrics
    vs.watch_duration_minutes,
    vs.completion_percentage,

    -- Derived Metrics
    CASE 
        WHEN vs.completion_percentage >= 90 THEN true
        ELSE false
    END AS is_completed_session,

    -- Technical Attributes
    vs.device_type,
    vs.quality_level,

    -- Helper Metric for Power BI
    1 AS session_count

FROM raw.viewing_sessions vs
