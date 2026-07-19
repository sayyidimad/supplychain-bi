-- Staging: orders
-- Cleaning: standarisasi nama market/region, guard shipping_date < order_date
-- (data quality check untuk outlier tanggal).

with source as (

    select * from {{ source('oltp', 'orders') }}

)

select
    order_id,
    customer_id,
    order_date,
    upper(trim(order_status))        as order_status,
    trim(market)                      as market,
    trim(order_region)                 as order_region,
    trim(order_country)                 as order_country,
    trim(order_state)                    as order_state,
    trim(order_city)                      as order_city,
    order_zipcode,
    trim(shipping_mode)                    as shipping_mode,
    trim(payment_type)                     as payment_type, -- kolom payment_type ditambahkan
    days_for_shipment_scheduled,
    case
        when shipping_date < order_date then null  -- outlier: tanggal kirim < tanggal order
        else shipping_date
    end                                       as shipping_date
from source
where order_id is not null
  and order_date is not null
