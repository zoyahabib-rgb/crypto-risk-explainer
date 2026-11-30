{{ config(materialized='view') }}
-- Last 3 days of snapshots, for the small "price today" trend lines on the Live page.
select
    l.coin_id, m.symbol, m.name, l.price_usd, l.loaded_at
from {{ source('raw', 'live_prices') }} l
join {{ ref('coin_metadata') }} m using (coin_id)
where l.loaded_at >= dateadd(day, -3, sysdate())
