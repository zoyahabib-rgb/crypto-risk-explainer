-- one row per coin per day (the API adds an extra "right now" point: keep the latest per day)
select
    coin_id,
    price_ts::date as price_date,
    price_usd,
    market_cap_usd,
    volume_usd
from {{ source('raw', 'coin_market_raw') }}
where price_usd is not null
qualify row_number() over (
    partition by coin_id, price_ts::date order by price_ts desc, loaded_at desc) = 1
