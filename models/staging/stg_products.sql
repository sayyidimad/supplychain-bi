-- Staging: products
-- Outlier handling: product_price tidak boleh negatif (data quality guard).

with source as (

    select * from {{ source('oltp', 'products') }}

)

select
    product_card_id,
    category_id,
    trim(product_name)                as product_name,
    product_description,
    product_image,
    case
        when product_price < 0 then null   -- outlier: harga negatif dianggap invalid
        else product_price
    end                                  as product_price,
    coalesce(product_status, 0)            as product_status
from source
where product_card_id is not null
