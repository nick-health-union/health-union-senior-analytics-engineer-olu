-- One row per author, community and month, from the author's first published month
-- to the latest month in the data. Silent months are kept as zeros so gaps show.
WITH months AS (

    SELECT DISTINCT month_start_date AS activity_month
    FROM {{ ref('dim_dates') }}

),

author_months AS (

    SELECT
        authors.author_key,
        authors.community_key,
        months.activity_month
    FROM {{ ref('dim_authors') }} AS authors
    INNER JOIN months
        ON months.activity_month >= DATE_TRUNC('month', authors.first_published_date)

),

monthly_posts AS (

    SELECT
        author_key,
        DATE_TRUNC('month', published_date)::DATE AS activity_month,
        COUNT(*) AS published_count,
        COUNT(*) FILTER (WHERE post_type = 'post') AS article_count,
        COUNT(*) FILTER (WHERE post_type = 'story') AS story_count,
        COUNT(*) FILTER (WHERE post_type = 'q_and_a') AS q_and_a_count,
        COUNT(DISTINCT published_date) AS publish_day_count,
        SUM(comment_count) AS comment_count
    FROM {{ ref('fct_published_posts') }}
    GROUP BY 1, 2

)

SELECT
    {{ dbt_utils.generate_surrogate_key(['author_months.author_key', 'author_months.activity_month']) }}
        AS author_month_key,
    author_months.author_key,
    author_months.community_key,
    author_months.activity_month,
    COALESCE(monthly_posts.published_count, 0) AS published_count,
    COALESCE(monthly_posts.article_count, 0) AS article_count,
    COALESCE(monthly_posts.story_count, 0) AS story_count,
    COALESCE(monthly_posts.q_and_a_count, 0) AS q_and_a_count,
    COALESCE(monthly_posts.publish_day_count, 0) AS publish_day_count,
    COALESCE(monthly_posts.comment_count, 0) AS comment_count,
    monthly_posts.author_key IS NULL AS is_gap_month

FROM author_months
LEFT JOIN monthly_posts
    ON
        author_months.author_key = monthly_posts.author_key
        AND author_months.activity_month = monthly_posts.activity_month
