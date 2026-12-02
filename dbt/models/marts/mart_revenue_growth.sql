with monthly_revenue as (
    select
        cast(date_trunc('month', date_key) as date) as month_start,
        sum(total_amount) as revenue
    from {{ ref('fact_sales') }}
    group by 1
),
lagged_revenue as (
    select
        month_start,
        revenue,
        lag(month_start) over (
            order by month_start
        ) as prior_month,
        lag(revenue) over (
            order by month_start
        ) as prior_revenue
    from monthly_revenue
),
comparable_revenue as (
    select
        month_start,
        revenue,
        case
            when date_diff('month', prior_month, month_start) = 1
                then prior_revenue
        end as previous_month_revenue
    from lagged_revenue
)
select
    strftime(month_start, '%Y-%m') as ym,
    revenue,
    previous_month_revenue,
    round(
        100.0 * (revenue - previous_month_revenue)
        / nullif(previous_month_revenue, 0),
        2
    ) as revenue_growth_pct
from comparable_revenue
