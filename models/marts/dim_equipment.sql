with equipment as (

    select * from {{ ref('stg_example_source__equipment') }}

)

select
    equipment_id,
    equipment_name,
    equipment_type,
    site_code,
    commissioned_date
from equipment
