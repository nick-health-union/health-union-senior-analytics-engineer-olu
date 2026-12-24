-- One row per UTC calendar day, covering whole months of published content.
WITH bounds AS (

    SELECT
        MIN(published_month) AS first_day,
        (MAX(published_month) + INTERVAL '1 month - 1 day')::DATE AS last_day
    FROM {{ ref('int_published_content') }}

),

days AS (

    SELECT GENERATE_SERIES(first_day, last_day, INTERVAL '1 day')::DATE AS date_day
    FROM bounds

)

SELECT
    date_day,
    DATE_TRUNC('week', date_day)::DATE AS week_start_date,
    DATE_TRUNC('month', date_day)::DATE AS month_start_date,
    DATE_TRUNC('quarter', date_day)::DATE AS quarter_start_date,
    EXTRACT(YEAR FROM date_day)::INTEGER AS year_number,
    EXTRACT(MONTH FROM date_day)::INTEGER AS month_number,
    TO_CHAR(date_day, 'FMMonth') AS month_name,
    EXTRACT(ISODOW FROM date_day)::INTEGER AS iso_day_of_week

FROM days
