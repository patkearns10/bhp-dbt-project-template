with events as (

    select * from {{ ref('int_equipment_event__durations') }}

),

equipment as (

    select * from {{ ref('dim_equipment') }}

)

select
    events.event_id,
    events.equipment_id,
    equipment.site_code,
    events.event_type,
    cast(events.event_started_at as date) as event_date,
    events.event_started_at,
    events.event_ended_at,
    events.event_duration_minutes
from events
left join equipment
    on events.equipment_id = equipment.equipment_id
