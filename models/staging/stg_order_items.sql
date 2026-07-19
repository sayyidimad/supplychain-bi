-- Staging: order_items
-- Outlier handling: quantity & price tidak boleh negatif/nol untuk quantity.

with source as (

    select * from {{ source('oltp', 'order_items') }}

)

select
    order_item_id,
    order_id,
    product_card_id,
    case when order_item_quantity <= 0 then 1 else order_item_quantity end as order_item_quantity,
    order_item_product_price,
    coalesce(order_item_discount, 0)        as order_item_discount,
    coalesce(order_item_discount_rate, 0)    as order_item_discount_rate,
    sales,
    order_item_total,
    order_item_profit_ratio,
    benefit_per_order,
    order_profit_per_order,
    days_for_shipping_real,
    coalesce(late_delivery_risk, 0)            as late_delivery_risk,
    coalesce(trim(delivery_status), 'Unknown')   as delivery_status
from source
where order_item_id is not null
  and order_id is not null
