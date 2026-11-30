-- Run once in Snowflake (Workspaces). Adds the table for near-live prices.
create table if not exists CRYPTO.RAW.LIVE_PRICES (
  COIN_ID            varchar,
  PRICE_USD          float,
  MARKET_CAP_USD     float,
  VOLUME_24H_USD     float,
  CHANGE_24H_PCT     float,          -- % change CoinGecko reports for the last 24 hours
  SOURCE_UPDATED_AT  timestamp_ntz,  -- when CoinGecko last updated this price (UTC)
  LOADED_AT          timestamp_ntz default sysdate()   -- sysdate() = true UTC
);
