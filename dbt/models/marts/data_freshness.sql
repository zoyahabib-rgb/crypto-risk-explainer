{{ config(materialized='view') }}
with t as (
    select greatest(
        coalesce((select max(loaded_at) from {{ source('raw', 'live_prices') }}), '2000-01-01'::timestamp_ntz),
        convert_timezone('America/Los_Angeles', 'UTC', (select max(loaded_at) from {{ source('raw', 'coin_market_raw') }}))::timestamp_ntz
    ) as last_updated_utc
)
select
    last_updated_utc,
    convert_timezone('UTC', 'Europe/Stockholm', last_updated_utc)::timestamp_ntz as last_updated_stockholm
from t
