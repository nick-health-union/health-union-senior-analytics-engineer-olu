-- If a live item of a type we leave out has comments, readers are engaging with
-- something our definition of authored content misses, so the list needs a review.
SELECT
    community_prefix,
    post_id,
    post_type,
    comment_count
FROM {{ ref('int_posts_unioned') }}
WHERE
    post_status = 'publish'
    AND comment_count > 0
    AND post_type NOT IN ({{ authored_content_types() }})
