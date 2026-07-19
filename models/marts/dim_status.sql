-- dim_status
-- Junk dimension: gabungan order_status + delivery_status + late_delivery_risk
-- (kombinasi kardinalitas rendah, lebih efisien sebagai 1 dimensi gabungan
-- ketimbang 3 dimensi terpisah).

with stg as (

    select distinct
        o.order_status,
        oi.delivery_status,
        oi.late_delivery_risk
    from {{ ref('stg_order_items') }} oi
    left join {{ ref('stg_orders') }} o on oi.order_id = o.order_id

)

select
    row_number() over (
        order by order_status, delivery_status, late_delivery_risk
    )                       as status_key,
    order_status,
    delivery_status,
    late_delivery_risk
from stg
