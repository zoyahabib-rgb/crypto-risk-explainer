create warehouse if not exists CRYPTO_WH warehouse_size = 'XSMALL' auto_suspend = 60 auto_resume = true;
create database if not exists CRYPTO;
create schema if not exists CRYPTO.RAW;
create schema if not exists CRYPTO.ANALYTICS;

create table if not exists CRYPTO.RAW.COIN_MARKET_RAW (
  COIN_ID        varchar,
  PRICE_TS       timestamp_ntz,
  PRICE_USD      float,
  MARKET_CAP_USD float,
  VOLUME_USD     float,
  LOADED_AT      timestamp_ntz default current_timestamp()
);

-- landing table, emptied on every run, then MERGEd into the raw table (idempotent loads)
create table if not exists CRYPTO.RAW.COIN_MARKET_STAGE like CRYPTO.RAW.COIN_MARKET_RAW;

create table if not exists CRYPTO.RAW.GLOBAL_RAW (
  LOADED_AT timestamp_ntz default current_timestamp(),
  PAYLOAD   variant
);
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
