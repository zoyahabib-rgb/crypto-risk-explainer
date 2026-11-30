# Crypto Risk Explained
A beginner-friendly crypto data pipeline + Power BI dashboard that explains market cap, shows stable vs
volatile coins and compares risk between 10 coins.

**CoinGecko API → Python → Snowflake (RAW) → dbt (staging → intermediate → marts) → Power BI**

## Run it
1. `pip install -r requirements.txt`, copy `.env.example` to `.env` and fill it in.
2. Run `snowflake/setup.sql` in a Snowflake worksheet.
3. `python ingestion/fetch_coingecko.py` (safe to re-run; loads are MERGEd).
4. `cd dbt && cp profiles.yml.example ~/.dbt/profiles.yml && dbt seed && dbt run && dbt test`
5. Build the dashboard following `powerbi/dashboard_spec.md`.

## Key decisions
- **365-day free-plan limit & empty 30-day average:** all 365 days are loaded, but the 30-day measures are
  NULL until a full window exists (no misleading partial averages). The dashboard starts at the first day where
  every metric is filled (~335 days shown). Daily runs append to RAW, so history grows past 365 days.
- **Real market share:** dominance comes from CoinGecko `/global`, not from the 10 coins (peer feedback).
- **Plain-English metric names + tooltips**, disclaimer and "last updated" on every page (peer feedback).
- **Risk vs return uses all 10 coins**; risk labels use thresholds set in `dbt_project.yml` vars.
- Two stablecoins (USDT, USDC) are included as the "stable" contrast to volatile coins.

## Limitations
Educational only, not financial advice. Prices are daily (UTC); `/global` is a single current snapshot per run;
volatility is a backward-looking measure.
