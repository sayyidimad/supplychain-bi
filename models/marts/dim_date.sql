-- dim_date
-- Dibangun dari union seluruh tanggal yang dipakai (order_date & shipping_date)
-- supaya satu dim_date bisa di-join ke dua role: order_date_key & shipping_date_key.

with all_dates as (

    select order_date::date as date_value from {{ ref('stg_orders') }}
    union
    select shipping_date::date as date_value
    from {{ ref('stg_orders') }}
    where shipping_date is not null

),

distinct_dates as (

    select distinct date_value
    from all_dates
    where date_value is not null

)

select
    cast(to_char(date_value, 'YYYYMMDD') as integer) as date_key,
    date_value                                          as full_date,
    extract(day from date_value)                          as day,
    extract(month from date_value)                          as month,
    to_char(date_value, 'Month')                             as month_name,
    extract(quarter from date_value)                           as quarter,
    extract(year from date_value)                               as year,
    extract(isodow from date_value)                              as day_of_week,
    to_char(date_value, 'Day')                                    as day_name,
    case
        when extract(isodow from date_value) in (6, 7) then true
        else false
    end                                                              as is_weekend
from distinct_dates
