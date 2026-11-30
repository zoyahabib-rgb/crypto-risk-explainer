"""CoinGecko -> Snowflake RAW.

Fetches up to 365 days of daily price / market cap / volume for 10 coins
(free-plan limit) and one snapshot of the /global endpoint (true market dominance).
Re-running is safe: rows are MERGEd on (coin_id, price_ts), so history grows
beyond 365 days if you schedule it daily.
"""
import json
import os
import time

import pandas as pd
import requests
import snowflake.connector
from dotenv import load_dotenv
from snowflake.connector.pandas_tools import write_pandas

load_dotenv(override=True)
BASE = "https://api.coingecko.com/api/v3"
DAYS = 365  # free plan maximum
COINS = ["bitcoin", "ethereum", "tether", "ripple", "binancecoin",
         "solana", "usd-coin", "dogecoin", "cardano", "tron"]

HEADERS = {"accept": "application/json"}
if os.getenv("COINGECKO_API_KEY"):
    HEADERS["x-cg-demo-api-key"] = os.environ["COINGECKO_API_KEY"]


def get(path, params=None, retries=5):
    for attempt in range(retries):
        r = requests.get(BASE + path, headers=HEADERS, params=params, timeout=30)
        if r.status_code == 429:  # rate limited: back off and retry
            time.sleep(30 * (attempt + 1))
            continue
        r.raise_for_status()
        return r.json()
    raise RuntimeError(f"CoinGecko kept rate-limiting {path}")


def fetch_coin(coin_id):
    data = get(f"/coins/{coin_id}/market_chart",
               {"vs_currency": "usd", "days": DAYS, "interval": "daily"})
    df = pd.DataFrame(data["prices"], columns=["ts_ms", "PRICE_USD"])
    df["MARKET_CAP_USD"] = [x[1] for x in data["market_caps"]][: len(df)]
    df["VOLUME_USD"] = [x[1] for x in data["total_volumes"]][: len(df)]
    df["COIN_ID"] = coin_id
    df["PRICE_TS"] = pd.to_datetime(df["ts_ms"], unit="ms", utc=True).dt.tz_localize(None)
    return df[["COIN_ID", "PRICE_TS", "PRICE_USD", "MARKET_CAP_USD", "VOLUME_USD"]]


def connect():
    return snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"], user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"], warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        database=os.environ["SNOWFLAKE_DATABASE"], schema="RAW",
        role=os.getenv("SNOWFLAKE_ROLE") or None)


def main():
    frames = []
    for coin in COINS:
        print(f"fetching {coin}")
        frames.append(fetch_coin(coin))
        time.sleep(3)  # stay under the free-plan rate limit
    prices = pd.concat(frames, ignore_index=True)

    print("fetching global snapshot")
    time.sleep(30)  # let the rate limit cool down before the last call
    global_data = get("/global")  # get() retries automatically on 429

    conn = connect()
    cur = conn.cursor()
    cur.execute("truncate table COIN_MARKET_STAGE")
    write_pandas(conn, prices, "COIN_MARKET_STAGE", schema="RAW", use_logical_type=True)
    cur.execute("""
        merge into COIN_MARKET_RAW t
        using (select COIN_ID, PRICE_TS, PRICE_USD, MARKET_CAP_USD, VOLUME_USD
               from COIN_MARKET_STAGE) s
          on t.COIN_ID = s.COIN_ID and t.PRICE_TS = s.PRICE_TS
        when matched then update set PRICE_USD = s.PRICE_USD,
             MARKET_CAP_USD = s.MARKET_CAP_USD, VOLUME_USD = s.VOLUME_USD
        when not matched then insert (COIN_ID, PRICE_TS, PRICE_USD, MARKET_CAP_USD, VOLUME_USD)
             values (s.COIN_ID, s.PRICE_TS, s.PRICE_USD, s.MARKET_CAP_USD, s.VOLUME_USD)""")
    cur.execute("insert into GLOBAL_RAW (PAYLOAD) select parse_json(%s)", (json.dumps(global_data),))
    conn.commit()
    print(f"done: {len(prices)} price rows processed")


if __name__ == "__main__":
    main()
