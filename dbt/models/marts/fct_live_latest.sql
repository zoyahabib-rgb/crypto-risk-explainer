{{ config(materialized='view') }}
-- Newest snapshot per coin. A VIEW, so Power BI always sees the latest data without re-running dbt.
select
    l.coin_id, m.symbol, m.name, m.category, m.is_stablecoin,
    l.price_usd, l.market_cap_usd, l.volume_24h_usd,
    l.change_24h_pct / 100 as change_24h,          -- as a fraction so Power BI can format as %
    l.source_updated_at, l.loaded_at
from {{ source('raw', 'live_prices') }} l
join {{ ref('coin_metadata') }} m using (coin_id)
qualify row_number() over (partition by l.coin_id order by l.loaded_at desc) = 1
