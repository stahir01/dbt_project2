{{
    config(materialized='table', tags=['shared'])
}}

{% set start_date = "to_date('2015-01-01')" %}
{% set end_date = "to_date('2030-12-31')" %}


WITH DATES_RAW AS (
    {{
        dbt_utils.date_spine(
            datepart="day",
            start_date=start_date,
            end_date=end_date
        )
    }}
),

DAYS_INFO AS (
    SELECT
        DATE_DAY AS CALENDAR_DATE,
        TO_NUMBER(TO_CHAR(DATE_DAY, 'YYYYMMDD')) AS DATE_KEY,
        EXTRACT(YEAR FROM DATE_DAY) AS YEAR,
        EXTRACT(QUARTER FROM DATE_DAY) AS QUARTER,
        EXTRACT(MONTH FROM DATE_DAY) AS MONTH,
        EXTRACT(DAY FROM DATE_DAY) AS DAY_OF_MONTH,
        EXTRACT(WEEK FROM DATE_DAY) AS WEEK_ISO,
        EXTRACT(DAYOFWEEK FROM DATE_DAY) AS DAY_OF_WEEK,
        EXTRACT(DAYOFYEAR FROM DATE_DAY) AS DAY_OF_YEAR,
        DATE_TRUNC('week', DATE_DAY) AS WEEK_START_DATE,
        DATE_TRUNC('month', DATE_DAY) AS MONTH_START_DATE,
        DATE_TRUNC('quarter', DATE_DAY) AS QUARTER_START_DATE,
        DATE_TRUNC('year', DATE_DAY) AS YEAR_START_DATE,
        COALESCE(
            EXTRACT(DAYOFWEEK FROM DATE_DAY) IN (1, 7),
            FALSE
        ) AS IS_WEEKEND
    FROM DATES_RAW
)

SELECT *
FROM DAYS_INFO
ORDER BY DATE_KEY
