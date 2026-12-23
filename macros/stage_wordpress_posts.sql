{#
    Every community's {prefix}_posts table has the same WordPress layout, so the
    staging logic lives here once. Adding a community means adding its source and
    a short stg_ model, then listing that model in int_posts_unioned.

    GMT dates before 2000 are WordPress placeholders for "never published"
    (such as 1970-01-01), so they become NULL.
#}
{% macro stage_wordpress_posts(community_prefix) %}
SELECT
    '{{ community_prefix }}' AS community_prefix,
    id AS post_id,
    post_author AS author_id,
    post_title,
    post_status,
    post_type,
    comment_count,
    CASE WHEN post_date_gmt >= '2000-01-01' THEN post_date_gmt END AS posted_at_gmt,
    CASE WHEN post_modified_gmt >= '2000-01-01' THEN post_modified_gmt END AS modified_at_gmt

FROM {{ source('wordpress', community_prefix ~ '_posts') }}
{% endmacro %}
