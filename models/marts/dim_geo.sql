-- dim_geo
-- Asumsi desain: dim_geo merepresentasikan GEOGRAFI TUJUAN PENGIRIMAN
-- order (market/region/country/state/city), bukan alamat asal customer
-- (alamat customer disimpan terpisah di dim_customer). Pemisahan ini
-- penting untuk analisis distribution bottleneck per wilayah tujuan.

with stg as (

    select distinct
        market,
        order_region,
        order_country,
        order_state,
        order_city
    from {{ ref('stg_orders') }}

)

select
    row_number() over (
        order by market, order_region, order_country, order_state, order_city
    )                       as geo_key,
    market,
    order_region,
    order_country,
    order_state,
    order_city
from stg
