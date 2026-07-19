-- dim_channel
-- GAP SUDAH DIPERBAIKI: Kolom "Type" (payment_type) dari raw CSV sudah
-- berhasil dipetakan ke OLTP pada tahap sebelumnya (orders.payment_type).
-- Model ini kini membentuk channel transaksi sebagai kombinasi antara
-- payment_type dan shipping_mode, agar lebih kaya.

with stg as (

    select distinct
        payment_type,
        shipping_mode
    from {{ ref('stg_orders') }}
    where payment_type is not null -- filter channel yang valid saja
)

select
    row_number() over (order by payment_type, shipping_mode) as channel_key,
    payment_type,
    shipping_mode
from stg
