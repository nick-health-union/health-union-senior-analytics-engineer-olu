-- The monthly table must hold every published item and comment exactly once,
-- per community. Any row returned is a community where the totals disagree.
WITH posts AS (

    SELECT
        community_key,
        COUNT(*) AS published_count,
        SUM(comment_count) AS comment_count
    FROM {{ ref('fct_published_posts') }}
    GROUP BY 1

),

monthly AS (

    SELECT
        community_key,
        SUM(published_count) AS published_count,
        SUM(comment_count) AS comment_count
    FROM {{ ref('fct_author_monthly_activity') }}
    GROUP BY 1

)

SELECT
    posts.community_key AS posts_community_key,
    monthly.community_key AS monthly_community_key,
    posts.published_count AS posts_published_count,
    monthly.published_count AS monthly_published_count,
    posts.comment_count AS posts_comment_count,
    monthly.comment_count AS monthly_comment_count

FROM posts
FULL OUTER JOIN monthly
    ON posts.community_key = monthly.community_key
WHERE
    posts.published_count IS DISTINCT FROM monthly.published_count
    OR posts.comment_count IS DISTINCT FROM monthly.comment_count
