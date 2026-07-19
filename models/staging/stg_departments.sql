with source as (

    select * from {{ source('oltp', 'departments') }}

)

select
    department_id,
    trim(department_name) as department_name
from source
where department_id is not null
