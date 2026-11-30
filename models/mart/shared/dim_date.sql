{{
    config(materialized='table', tags=['shared'])
}}

{% set start_date = "to_date('2015-01-01')" %}
{% set end_date = "to_date('2030-12-31')" %}


WITH dates_raw AS (
    {{
        dbt_utils.date_spine(
            datepart="day",
            start_date=start_date,
            end_date=end_date
        )
    }}
),

days_info AS (
    SELECT
        date_day AS calendar_date,
        to_number(to_char(date_day, 'YYYYMMDD')) AS date_key,
        extract(YEAR FROM date_day) AS year,
        extract(QUARTER FROM date_day) AS quarter,
        extract(MONTH FROM date_day) AS month,
        extract(DAY FROM date_day) AS day_of_month,
        extract(WEEK FROM date_day) AS week_iso,
        extract(DAYOFWEEK FROM date_day) AS day_of_week,
        extract(DAYOFYEAR FROM date_day) AS day_of_year,
        date_trunc('week', date_day) AS week_start_date,
        date_trunc('month', date_day) AS month_start_date,
        date_trunc('quarter', date_day) AS quarter_start_date,
        date_trunc('year', date_day) AS year_start_date,
        coalesce(extract(DAYOFWEEK FROM date_day) IN (1, 7),
        FALSE) AS is_weekend
    FROM dates_raw
)

SELECT *
FROM days_info
ORDER BY date_key
