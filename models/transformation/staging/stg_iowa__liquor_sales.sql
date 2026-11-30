{{
    config(materialized='view')
}}

WITH raw_data AS (
    SELECT 
        json:invoice_id::varchar as invoice_id,
        json:ordered_on::varchar::date as ordered_on,
        json:item_no::varchar as item_no,
        json:im_desc::varchar as item_description,
        json:category_code::varchar as category_code,
        json:category_name::varchar as category_name,
        json:county_fips_code::varchar as county_fips_code,
        json:county_name::varchar as county_name,
        json:pack::number(38, 0) as pack,
        json:bottle_volume_ml::number(38, 0) as bottle_volume_ml,
        json:sales_bottles::number(38, 0) as sales_bottles,
        json:state_bottle_cost::number(18, 2) as state_bottle_cost,
        json:sales_dollars::number(18, 2) as sales_dollars,
        json:sales_liters::number(18, 6) as sales_liters,
        json:sales_gallons::number(18, 6) as sales_gallons,
        current_timestamp() as loaded_at
    FROM {{ source('billing', 'IOWA_JSON_DATA') }}
)

SELECT * FROM raw_data
