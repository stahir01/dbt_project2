{{
    config(materialized='view')
}}

WITH RAW_DATA AS (
    SELECT
        JSON:invoice_id::VARCHAR AS INVOICE_ID,
        JSON:ordered_on::VARCHAR::DATE AS ORDERED_ON,
        JSON:item_no::VARCHAR AS ITEM_NO,
        JSON:im_desc::VARCHAR AS ITEM_DESCRIPTION,
        JSON:category_code::VARCHAR AS CATEGORY_CODE,
        JSON:category_name::VARCHAR AS CATEGORY_NAME,
        JSON:county_fips_code::VARCHAR AS COUNTY_FIPS_CODE,
        JSON:county_name::VARCHAR AS COUNTY_NAME,
        JSON:pack::NUMBER(38, 0) AS PACK,
        JSON:bottle_volume_ml::NUMBER(38, 0) AS BOTTLE_VOLUME_ML,
        JSON:sales_bottles::NUMBER(38, 0) AS SALES_BOTTLES,
        JSON:state_bottle_cost::NUMBER(18, 2) AS STATE_BOTTLE_COST,
        JSON:sales_dollars::NUMBER(18, 2) AS SALES_DOLLARS,
        JSON:sales_liters::NUMBER(18, 6) AS SALES_LITERS,
        JSON:sales_gallons::NUMBER(18, 6) AS SALES_GALLONS,
        CURRENT_TIMESTAMP() AS LOADED_AT
    FROM {{ source('billing', 'IOWA_JSON_DATA') }}
)

SELECT * FROM RAW_DATA
