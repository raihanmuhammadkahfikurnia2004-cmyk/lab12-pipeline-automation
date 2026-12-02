with product_revenue as (
    select
        p.category,
        p.product_id,
        p.product_name,
        sum(f.total_amount) as revenue
    from {{ ref('fact_sales') }} as f
    join {{ ref('dim_product') }} as p
        on f.product_id = p.product_id
    group by
        p.category,
        p.product_id,
        p.product_name
),
ranked_products as (
    select
        category,
        product_id,
        product_name,
        revenue,
        row_number() over (
            partition by category
            order by revenue desc, product_id asc
        ) as revenue_rank
    from product_revenue
)
select
    category,
    product_id,
    product_name,
    revenue,
    revenue_rank
from ranked_products
where revenue_rank <= 5
