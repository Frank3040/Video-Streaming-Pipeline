{{ config(materialized='table') }}

-- users dimension

SELECT *
FROM raw.users