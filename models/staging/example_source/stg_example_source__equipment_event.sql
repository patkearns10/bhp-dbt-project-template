with source as (

    select * from {{ ref('raw_equipment_event') }}

),

renamed as (

    select
        event_id,
        equipment_id,
        event_type,
        cast(event_started_at as timestamp_ntz) as event_started_at,
        cast(event_ended_at as timestamp_ntz) as event_ended_at
    from source

)

select * from renamed
