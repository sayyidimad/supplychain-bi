with source as (

    select * from {{ source('oltp', 'categories') }}

)

select
    category_id,
    trim(category_name) as category_name,
    department_id
from source
where category_id is not null
