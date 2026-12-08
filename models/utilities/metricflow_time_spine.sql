with days as (

    select
        dateadd(
            day,
            row_number() over (order by seq4()) - 1,
            cast('2015-01-01' as date)
        ) as date_day
    from table(generator(rowcount => 7305))

)

select date_day from days
