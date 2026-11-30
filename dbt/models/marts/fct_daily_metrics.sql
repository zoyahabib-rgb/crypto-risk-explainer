-- Dashboard window = first day with a full 30-day window onwards (~335 of 365 days).
with warm as (
    select * from {{ ref('int_coin_returns') }}
    where typical_daily_swing_30d is not null
),

calc as (
    select
        *,
        first_value(price_usd) over (partition by coin_id order by price_date) as start_price,
        max(price_usd) over (partition by coin_id order by price_date
                             rows between unbounded preceding and current row) as peak_price
    from warm
)

select
    c.coin_id, m.symbol, m.name, m.category, m.is_stablecoin,
    c.price_date, c.price_usd, c.market_cap_usd, c.volume_usd,
    c.market_cap_usd / nullif(c.price_usd, 0)  as implied_supply,      -- coins in circulation
    c.daily_return,
    c.avg_price_30d,
    c.typical_daily_swing_30d,                                          -- "typical daily move"
    100 * c.price_usd / c.start_price          as growth_of_100,        -- "what 100 USD became"
    c.price_usd / c.peak_price - 1             as drop_from_peak        -- "biggest drop from peak"
from calc c
join {{ ref('coin_metadata') }} m using (coin_id)
