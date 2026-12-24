-- depends_on: {{ ref('site_lookup') }}
-- One row per community prefix. The raw table lists 'cd' twice (site_id 3 and 19)
-- with otherwise identical values, so the lowest site_id is kept.
WITH ranked AS (

    SELECT
        site_id,
        LOWER(TRIM(prefix)) AS community_prefix,
        site_name AS community_name,
        RTRIM(site_url, '/') AS community_url,
        launch_date::DATE AS launch_date,
        ROW_NUMBER() OVER (
            PARTITION BY LOWER(TRIM(prefix))
            ORDER BY site_id
        ) AS prefix_rank

    FROM {{ source('wordpress', 'site_lookup') }}

)

SELECT
    site_id,
    community_prefix,
    community_name,
    community_url,
    launch_date

FROM ranked
WHERE prefix_rank = 1
