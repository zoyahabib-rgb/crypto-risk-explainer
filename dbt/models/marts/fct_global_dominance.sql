-- Real market share from CoinGecko's /global endpoint (whole market, not just our 10 coins).
-- /global only returns "today", so history builds up with each daily run.
with snap as (
    select loaded_at, payload:data as d from {{ source('raw', 'global_raw') }}
    qualify row_number() over (partition by loaded_at::date order by loaded_at desc) = 1
),

named as (
    select
        s.loaded_at::date                      as snapshot_date,
        upper(f.key)                           as symbol,
        f.value::float / 100                   as market_share,
        s.d:total_market_cap:usd::float        as total_market_cap_usd
    from snap s, lateral flatten(input => s.d:market_cap_percentage) f
)

select * from named
union all
select snapshot_date, 'OTHERS', 1 - sum(market_share), max(total_market_cap_usd)
from named group by snapshot_date
