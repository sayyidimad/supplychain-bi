-- fact_orders
-- GRAIN: 1 baris = 1 order item (order_item_id).
-- Level ini dipilih karena merupakan level paling atomic yang tersedia
-- di sumber data; metrik order-level (mis. total profit per order) tetap
-- bisa di-rollup lewat group by order_id.

with order_items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

dim_date as (

    select * from {{ ref('dim_date') }}

),

dim_customer as (

    select * from {{ ref('dim_customer') }}

),

dim_product as (

    select * from {{ ref('dim_product') }}

),

dim_geo as (

    select * from {{ ref('dim_geo') }}

),

dim_channel as (

    select * from {{ ref('dim_channel') }}

),

dim_status as (

    select * from {{ ref('dim_status') }}

),

joined as (

    select
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        oi.product_card_id,
        o.market,
        o.order_region,
        o.order_country,
        o.order_state,
        o.order_city,
        o.shipping_mode,
        o.payment_type,
        o.order_status,
        oi.delivery_status,
        oi.late_delivery_risk,
        o.order_date,
        o.shipping_date,
        oi.order_item_quantity,
        oi.order_item_product_price,
        oi.order_item_discount,
        oi.order_item_discount_rate,
        oi.sales,
        oi.order_item_total,
        oi.order_item_profit_ratio,
        oi.benefit_per_order,
        oi.order_profit_per_order,
        oi.days_for_shipping_real,
        o.days_for_shipment_scheduled
    from order_items oi
    left join orders o on oi.order_id = o.order_id

)

select
    j.order_item_id                                        as order_item_key,
    j.order_id,
    odate.date_key                                            as order_date_key,
    sdate.date_key                                             as shipping_date_key,
    cust.customer_key,
    prod.product_key,
    geo.geo_key,
    chan.channel_key,
    stat.status_key,
    j.order_item_quantity,
    j.order_item_product_price,
    j.order_item_discount,
    j.order_item_discount_rate,
    j.sales,
    j.order_item_total,
    j.order_item_profit_ratio,
    j.benefit_per_order,
    j.order_profit_per_order,
    j.days_for_shipping_real,
    j.days_for_shipment_scheduled
from joined j
left join dim_date odate    on j.order_date::date = odate.full_date
left join dim_date sdate    on j.shipping_date::date = sdate.full_date
left join dim_customer cust on j.customer_id = cust.customer_id
left join dim_product prod  on j.product_card_id = prod.product_card_id
left join dim_geo geo
    on  coalesce(j.market, '')        = coalesce(geo.market, '')
    and coalesce(j.order_region, '')  = coalesce(geo.order_region, '')
    and coalesce(j.order_country, '') = coalesce(geo.order_country, '')
    and coalesce(j.order_state, '')   = coalesce(geo.order_state, '')
    and coalesce(j.order_city, '')    = coalesce(geo.order_city, '')
left join dim_channel chan
    on  coalesce(j.payment_type, '')  = coalesce(chan.payment_type, '')
    and coalesce(j.shipping_mode, '') = coalesce(chan.shipping_mode, '')
left join dim_status stat
    on  coalesce(j.order_status, '')      = coalesce(stat.order_status, '')
    and coalesce(j.delivery_status, '')    = coalesce(stat.delivery_status, '')
    and coalesce(j.late_delivery_risk, -1) = coalesce(stat.late_delivery_risk, -1)
