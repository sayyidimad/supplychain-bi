-- dim_customer
-- Surrogate key dibuat dengan row_number agar tidak bergantung pada
-- natural key sumber (sesuai keputusan "pemilihan surrogate key").
-- TODO (improvement selanjutnya): ganti jadi SCD Type 2 untuk histori
-- perubahan atribut customer (lihat catatan "what I'd improve").

with stg as (

    select * from {{ ref('stg_customers') }}

)

select
    row_number() over (order by customer_id)        as customer_key,
    customer_id,
    customer_fname || ' ' || customer_lname           as full_name,
    customer_email,
    customer_segment,
    customer_street,
    customer_city,
    customer_state,
    customer_country,
    customer_zipcode,
    latitude,
    longitude
from stg
