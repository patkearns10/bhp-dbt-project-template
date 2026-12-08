with events as (

    select * from {{ ref('stg_example_source__equipment_event') }}

),

durations as (

    select
        event_id,
        equipment_id,
        event_type,
        event_started_at,
        event_ended_at,
        datediff('minute', event_started_at, event_ended_at) as event_duration_minutes
    from events

)

select * from durations
