-- One row per coin: feeds the "risk vs return" page (all 10 coins).
with agg as (
    select
        coin_id, symbol, name, category, is_stablecoin,
        min(price_date)                              as window_start,
        max(price_date)                              as window_end,
        max_by(price_usd, price_date) / min_by(price_usd, price_date) - 1 as price_change,
        stddev(daily_return)                         as typical_daily_swing,
        min(drop_from_peak)                          as biggest_drop_from_peak,
        max_by(market_cap_usd, price_date)           as latest_market_cap_usd
    from {{ ref('fct_daily_metrics') }}
    group by 1, 2, 3, 4, 5
)

select
    *,
    case
        when typical_daily_swing < {{ var('swing_low') }}  then 'Very low'
        when typical_daily_swing < {{ var('swing_mid') }}  then 'Moderate'
        when typical_daily_swing < {{ var('swing_high') }} then 'High'
        else 'Very high'
    end as risk_label,
    rank() over (order by typical_daily_swing desc) as riskiness_rank
from agg
