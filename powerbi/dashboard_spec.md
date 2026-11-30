# Power BI dashboard spec — "Crypto Risk Explained"

**Connect:** Snowflake connector → `CRYPTO.ANALYTICS` → import `FCT_DAILY_METRICS`, `FCT_RISK_SUMMARY`,
`FCT_GLOBAL_DOMINANCE`, `DATA_FRESHNESS`. (Import mode, refresh daily.)

## Footer on every page (partner feedback)
Text box: **"Educational only, not financial advice."** + card: `Last updated: [Last Updated]` (measure below).

## Beginner-friendly names (partner feedback) — rename columns in Power Query and add a tooltip page for each
| Technical term | Label shown | Tooltip text (one sentence) |
|---|---|---|
| Volatility (30d std. dev.) | **Typical daily move** | "How much the price usually jumps up or down in one day. Bigger = riskier." |
| Drawdown | **Drop from peak** / **Biggest drop from peak** | "How far the price is below its highest point so far." |
| Base 100 | **What 100 USD would have become** | "If you had put 100 USD in on the first day shown, this is its value now." |
| Market cap | **Market size (market cap)** | "Price of one coin × number of coins in existence." |
| Dominance | **Share of the whole crypto market** | "How much of all crypto's value belongs to this coin." |
| Stablecoin | **Stable coin (aims to stay at 1 USD)** | "Designed to hold the value of a dollar. Still not risk-free." |
| 30-day average | **Average price, last 30 days** | "Smooths out day-to-day noise to show the trend." |

## Page 1 — What is crypto & what is market cap?
- Slicer: coin (single select) → cards: Price, Market size, **Coins in circulation** (`implied_supply`), with the line
  "Price × coins = market size" so the formula is visible.
- Donut: **Share of the whole crypto market** from `FCT_GLOBAL_DOMINANCE` (latest snapshot, includes "OTHERS").
  Uses CoinGecko `/global`, so it reflects the real market, not just the 10 coins.
- Bar: Market size by coin (latest date).

## Page 2 — Stable or volatile?
- Line: **What 100 USD would have become** (`growth_of_100`), all coins, legend highlights stable coins; slicer on `category`.
- Bar: **Typical daily move** per coin (latest), sorted descending.
- Line: Price vs **Average price, last 30 days** for the selected coin.
- Line/area: **Drop from peak** for the selected coin.

## Page 3 — Compare risk between coins
- Scatter, **all 10 coins** (`FCT_RISK_SUMMARY`): X = Typical daily move, Y = Price change over the period,
  size = market size, legend = `risk_label`. Y-axis and X-axis titles in plain English.
- Table: coin, risk label, **Biggest drop from peak**, price change, rank. Conditional-format risk label.
- Text box "How to read this": top-left is good (more return, less risk); top-right is high risk, high reward.

## DAX measures
```DAX
Last Updated = "Last updated: " & FORMAT(MAX(DATA_FRESHNESS[LAST_UPDATED_UTC]), "d mmm yyyy HH:mm") & " UTC"

Latest Date = MAX(FCT_DAILY_METRICS[PRICE_DATE])

Latest Price =
CALCULATE(MAX(FCT_DAILY_METRICS[PRICE_USD]), FCT_DAILY_METRICS[PRICE_DATE] = [Latest Date])

Latest Market Size =
CALCULATE(MAX(FCT_DAILY_METRICS[MARKET_CAP_USD]), FCT_DAILY_METRICS[PRICE_DATE] = [Latest Date])

Coins in Circulation =
CALCULATE(MAX(FCT_DAILY_METRICS[IMPLIED_SUPPLY]), FCT_DAILY_METRICS[PRICE_DATE] = [Latest Date])

Typical Daily Move =
CALCULATE(MAX(FCT_DAILY_METRICS[TYPICAL_DAILY_SWING_30D]), FCT_DAILY_METRICS[PRICE_DATE] = [Latest Date])

Latest Dominance Date = MAX(FCT_GLOBAL_DOMINANCE[SNAPSHOT_DATE])
Market Share =
CALCULATE(SUM(FCT_GLOBAL_DOMINANCE[MARKET_SHARE]), FCT_GLOBAL_DOMINANCE[SNAPSHOT_DATE] = [Latest Dominance Date])
```
Format percentage measures as `0.0%`. Risk-label colours: Very low = green, Moderate = yellow, High = orange, Very high = red.

## Page 4 — Live market (near-live, updates every 30 minutes)
Sources: `FCT_LIVE_LATEST` and `FCT_LIVE_HISTORY` (views, always the newest snapshot).
- Cards / table: **Price now**, **Change in the last 24 hours** (green/red), **Market size** per coin.
- Small line charts (from `FCT_LIVE_HISTORY`): "Price over the last 3 days".
- Card: `Last updated` (measure above) so the viewer sees how fresh the data is.
- Add to every page footer: "Data source: CoinGecko" (required attribution on the free plan).

### How "live" is delivered
`ingestion/fetch_live_prices.py` makes ONE CoinGecko call every 30 min (GitHub Actions) and appends to `RAW.LIVE_PRICES`.
Power BI Desktop: press **Refresh** for instant new data (use this in the live demo).
Published report: set scheduled refresh in the Power BI service; the allowed frequency depends on the licence.
