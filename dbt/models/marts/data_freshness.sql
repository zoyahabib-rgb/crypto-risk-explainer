{{ config(materialized='view') }}
-- One row for the "Last updated" label. Live snapshots use sysdate() (true UTC).
-- The daily table's default timestamp is in the account's local time (Los Angeles),
-- so it is converted to UTC before comparing.
select greatest(
    coalesce((select max(loaded_at) from {{ source('raw', 'live_prices') }}), '2000-01-01'::timestamp_ntz),
    convert_timezone('America/Los_Angeles', 'UTC', (select max(loaded_at) from {{ source('raw', 'coin_market_raw') }}))::timestamp_ntz
) as last_updated_utc
