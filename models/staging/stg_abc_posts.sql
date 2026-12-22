SELECT
    'abc' AS community_prefix,
    id AS post_id,
    post_author AS author_id,
    post_date AS created_at,
    post_date_gmt AS created_at_gmt,
    post_title,
    post_status,
    post_type,
    comment_count

FROM {{ source('wordpress', 'abc_posts') }}