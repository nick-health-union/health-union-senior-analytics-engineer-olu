-- One row per author per community: how often they publish and whether they have
-- gone quiet. Measured as of the last published date in the data, not today,
-- because the data is a fixed extract.
WITH as_of AS (

    SELECT MAX(published_date) AS as_of_date
    FROM {{ ref('int_published_content') }}

),

cadence AS (

    SELECT
        author_key,
        COUNT(*) AS publish_day_count,
        MAX(published_date) AS last_published_date,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_since_previous_publish) AS median_gap_days,
        MAX(days_since_previous_publish) AS longest_gap_days
    FROM {{ ref('int_author_publish_gaps') }}
    GROUP BY author_key

),

measured AS (

    SELECT
        authors.author_key,
        authors.community_key,
        as_of.as_of_date,
        cadence.last_published_date,
        cadence.publish_day_count,
        cadence.median_gap_days,
        cadence.longest_gap_days,
        as_of.as_of_date - cadence.last_published_date AS days_since_last_publish
    FROM {{ ref('dim_authors') }} AS authors
    INNER JOIN cadence
        ON authors.author_key = cadence.author_key
    CROSS JOIN as_of

)

SELECT
    author_key,
    community_key,
    as_of_date,
    last_published_date,
    publish_day_count,
    median_gap_days,
    longest_gap_days,
    days_since_last_publish,
    CASE
        WHEN publish_day_count < {{ var('min_publish_days_for_cadence') }} THEN 'not_enough_history'
        WHEN
            days_since_last_publish >= {{ var('quiet_min_days') }}
            AND days_since_last_publish >= {{ var('quiet_gap_multiplier') }} * median_gap_days
            THEN 'quiet'
        ELSE 'on_track'
    END AS publishing_status

FROM measured
