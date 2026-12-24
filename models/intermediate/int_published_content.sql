-- Live, author-written content: the one place where "published content" is defined.
SELECT
    {{ dbt_utils.generate_surrogate_key(['community_prefix', 'post_id']) }} AS post_key,
    {{ dbt_utils.generate_surrogate_key(['community_prefix']) }} AS community_key,
    {{ dbt_utils.generate_surrogate_key(['community_prefix', 'author_id']) }} AS author_key,
    community_prefix,
    post_id,
    author_id,
    post_title,
    post_type,
    comment_count,
    posted_at_gmt AS published_at_gmt,
    posted_at_gmt::DATE AS published_date,
    DATE_TRUNC('month', posted_at_gmt)::DATE AS published_month

FROM {{ ref('int_posts_unioned') }}
WHERE
    post_status = 'publish'
    AND post_type IN ({{ authored_content_types() }})
    -- WordPress's install placeholder and a staff test, not real content
    AND LOWER(TRIM(COALESCE(post_title, ''))) NOT IN ('hello world!', 'test question')
