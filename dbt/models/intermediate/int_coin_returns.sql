-- Calculated on the FULL history. The 30-day measures are NULL until 30 days exist
-- (no misleading half-empty averages); fct_daily_metrics then starts the dashboard
-- at the first day where everything is filled in.
{% set w = var('window_days') - 1 %}

with base as (
    select
        *,
        price_usd / lag(price_usd) over (partition by coin_id order by price_date) - 1 as daily_return
    from {{ ref('stg_coin_prices') }}
)

select
    *,
    case when count(price_usd) over (partition by coin_id order by price_date
                rows between {{ w }} preceding and current row) = {{ var('window_days') }}
         then avg(price_usd) over (partition by coin_id order by price_date
                rows between {{ w }} preceding and current row) end as avg_price_30d,
    case when count(daily_return) over (partition by coin_id order by price_date
                rows between {{ w }} preceding and current row) = {{ var('window_days') }}
         then stddev(daily_return) over (partition by coin_id order by price_date
                rows between {{ w }} preceding and current row) end as typical_daily_swing_30d
from base
