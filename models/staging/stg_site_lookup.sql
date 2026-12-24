SELECT
    site_id,
    prefix AS community_prefix,
    site_name AS community_name,
    site_url AS community_url,
    launch_date

FROM {{ source('wordpress', 'site_lookup') }} 