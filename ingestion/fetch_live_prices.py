"""Near-live prices: ONE CoinGecko call for all 10 coins, appended to RAW.LIVE_PRICES.
Meant to run every 30 minutes (GitHub Actions) or by hand before a demo."""
import os
from datetime import datetime, timezone

import requests
import snowflake.connector
from dotenv import load_dotenv

load_dotenv(override=True)
BASE = "https://api.coingecko.com/api/v3"
COINS = ["bitcoin", "ethereum", "tether", "ripple", "binancecoin",
         "solana", "usd-coin", "dogecoin", "cardano", "tron"]

headers = {"accept": "application/json"}
if os.getenv("COINGECKO_API_KEY"):
    headers["x-cg-demo-api-key"] = os.environ["COINGECKO_API_KEY"]


def utc_text(iso):
    if not iso:
        return None
    d = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone(timezone.utc)
    return d.strftime("%Y-%m-%d %H:%M:%S")


def main():
    r = requests.get(f"{BASE}/coins/markets", headers=headers, timeout=30, params={
        "vs_currency": "usd", "ids": ",".join(COINS), "per_page": 10,
        "price_change_percentage": "24h"})
    r.raise_for_status()
    rows = [(c["id"], c["current_price"], c["market_cap"], c["total_volume"],
             c.get("price_change_percentage_24h"), utc_text(c.get("last_updated")))
            for c in r.json()]

    conn = snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"], user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"], warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        database=os.environ["SNOWFLAKE_DATABASE"], schema="RAW",
        role=os.getenv("SNOWFLAKE_ROLE") or None)
    cur = conn.cursor()
    cur.executemany(
        "insert into LIVE_PRICES (COIN_ID, PRICE_USD, MARKET_CAP_USD, VOLUME_24H_USD, "
        "CHANGE_24H_PCT, SOURCE_UPDATED_AT) values (%s, %s, %s, %s, %s, %s)", rows)
    conn.commit()
    conn.close()
    print(f"live prices saved: {len(rows)} coins at {datetime.now(timezone.utc):%Y-%m-%d %H:%M} UTC")


if __name__ == "__main__":
    main()
