-- Every row from every community, whatever its type or status.
{% set prefixes = ['abc', 'aks', 'alz', 'cf', 'macd'] %}

{% for prefix in prefixes %}
SELECT
    community_prefix,
    post_id,
    author_id,
    post_title,
    post_status,
    post_type,
    comment_count,
    posted_at_gmt,
    modified_at_gmt
FROM {{ ref('stg_' ~ prefix ~ '_posts') }}
{% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
