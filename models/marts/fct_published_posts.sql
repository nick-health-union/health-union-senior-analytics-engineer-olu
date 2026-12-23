-- One row per live, author-written item in one community.
SELECT
    post_key,
    community_key,
    author_key,
    published_date,
    published_at_gmt,
    post_id,
    post_type,
    post_title,
    comment_count

FROM {{ ref('int_published_content') }}
