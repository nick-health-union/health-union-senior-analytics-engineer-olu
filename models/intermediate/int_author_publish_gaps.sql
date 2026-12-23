-- One row per author, community and day they published, with the days since their
-- previous publishing day. Several items on one day count as one publishing day.
WITH publish_days AS (

    SELECT DISTINCT
        author_key,
        published_date
    FROM {{ ref('int_published_content') }}

)

SELECT
    author_key,
    published_date,
    published_date - LAG(published_date) OVER (
        PARTITION BY author_key
        ORDER BY published_date
    ) AS days_since_previous_publish

FROM publish_days
