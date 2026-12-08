with source as (

    select * from {{ ref('raw_equipment') }}

),

renamed as (

    select
        equipment_id,
        equipment_name,
        equipment_type,
        site_code,
        cast(commissioned_date as date) as commissioned_date
    from source

)

select * from renamed
