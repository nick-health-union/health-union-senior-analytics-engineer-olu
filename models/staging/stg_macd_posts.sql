-- depends_on: {{ ref('macd_posts') }}
-- (the raw table is loaded by a seed, so this makes dbt build load it first)
{{ stage_wordpress_posts('macd') }}
