-- dim_product
-- Denormalisasi product + category + department jadi satu dimensi
-- (standard star-schema practice: dimension table boleh denormalized).

with products as (

    select * from {{ ref('stg_products') }}

),

categories as (

    select * from {{ ref('stg_categories') }}

),

departments as (

    select * from {{ ref('stg_departments') }}

),

joined as (

    select
        p.product_card_id,
        p.product_name,
        p.product_description,
        p.product_price,
        p.product_status,
        c.category_name,
        d.department_name
    from products p
    left join categories c on p.category_id = c.category_id
    left join departments d on c.department_id = d.department_id

)

select
    row_number() over (order by product_card_id) as product_key,
    product_card_id,
    product_name,
    product_description,
    category_name,
    department_name,
    product_price,
    product_status
from joined
