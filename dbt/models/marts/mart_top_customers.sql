with customer_spending as (
    select
        c.customer_id,
        c.customer_name,
        c.region,
        sum(f.total_amount) as total_spending
    from {{ ref('fact_sales') }} as f
    join {{ ref('dim_customer') }} as c
        on f.customer_id = c.customer_id
    group by
        c.customer_id,
        c.customer_name,
        c.region
)
select
    customer_id,
    customer_name,
    region,
    total_spending,
    row_number() over (
        order by total_spending desc, customer_id asc
    ) as spending_rank
from customer_spending
