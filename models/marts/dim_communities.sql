-- One row per community found in either the site lookup or the posts data, so
-- content from a community missing from the lookup (cf) is never dropped.
WITH prefixes AS (

    SELECT community_prefix FROM {{ ref('stg_site_lookup') }}
    UNION
    SELECT community_prefix FROM {{ ref('int_posts_unioned') }}

),

with_posts AS (

    SELECT DISTINCT community_prefix FROM {{ ref('int_posts_unioned') }}

)

SELECT
    {{ dbt_utils.generate_surrogate_key(['prefixes.community_prefix']) }} AS community_key,
    prefixes.community_prefix,
    lookup.site_id,
    COALESCE(lookup.community_name, 'Unknown (' || prefixes.community_prefix || ')') AS community_name,
    lookup.community_url,
    lookup.launch_date,
    lookup.community_prefix IS NOT NULL AS is_in_site_lookup,
    with_posts.community_prefix IS NOT NULL AS has_posts_data

FROM prefixes
LEFT JOIN {{ ref('stg_site_lookup') }} AS lookup
    ON prefixes.community_prefix = lookup.community_prefix
LEFT JOIN with_posts
    ON prefixes.community_prefix = with_posts.community_prefix
