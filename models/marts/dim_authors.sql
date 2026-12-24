-- One row per author ID per community. The same ID on two sites is two rows,
-- because each WordPress install assigns its own IDs.
SELECT
    author_key,
    community_key,
    community_prefix,
    author_id,
    MIN(published_date) AS first_published_date,
    MAX(published_date) AS last_published_date

FROM {{ ref('int_published_content') }}
GROUP BY
    author_key,
    community_key,
    community_prefix,
    author_id
