-- Staging: customers
-- Cleaning: trim string, lower-case email, dedup berdasarkan natural key
-- customer_id (guard terhadap duplikat baris yang mungkin masuk saat load).

with source as (

    select * from {{ source('oltp', 'customers') }}

),

cleaned as (

    select
        customer_id,
        trim(customer_fname)               as customer_fname,
        trim(customer_lname)                as customer_lname,
        lower(trim(customer_email))          as customer_email,
        coalesce(trim(customer_segment), 'Unknown') as customer_segment,
        trim(customer_street)                  as customer_street,
        trim(customer_city)                     as customer_city,
        trim(customer_state)                     as customer_state,
        trim(customer_country)                    as customer_country,
        customer_zipcode,
        latitude,
        longitude
    from source
    where customer_id is not null   -- handling missing key

),

deduped as (

    select
        *,
        row_number() over (
            partition by customer_id
            order by customer_id
        ) as row_num
    from cleaned

)

select
    customer_id,
    customer_fname,
    customer_lname,
    customer_email,
    customer_segment,
    customer_street,
    customer_city,
    customer_state,
    customer_country,
    customer_zipcode,
    latitude,
    longitude
from deduped
where row_num = 1   -- handling duplikat
