select
    strftime(f.date_key, '%Y-%m') as ym,
    c.region,
    sum(f.total_amount) as revenue
from {{ ref('fact_sales') }} as f
join {{ ref('dim_customer') }} as c
    on f.customer_id = c.customer_id
group by 1, 2
