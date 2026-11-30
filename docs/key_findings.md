# Key findings: risk summary (query result of 29 Nov 2026)

Source: `CRYPTO.ANALYTICS.FCT_RISK_SUMMARY`, built by dbt from CoinGecko daily data.
Window: about 335 days ending 29 Nov 2026 (the first 30 days are the warm-up for the 30-day measures).
Risk labels use thresholds set in `dbt/dbt_project.yml`: typical daily move < 0.5 % Very low, < 2.5 % Moderate, < 4 % High, otherwise Very high.

| Rank | Coin | Risk label | Typical daily move (%) | Price change over period (%) |
|---|---|---|---|---|
| 1 | ADA  | High     | 3.89 | -59.1 |
| 2 | DOGE | High     | 3.40 | -53.2 |
| 3 | XRP  | High     | 3.37 | -49.1 |
| 4 | SOL  | High     | 3.25 | -41.8 |
| 5 | ETH  | High     | 3.17 | -43.6 |
| 6 | BNB  | Moderate | 2.36 | -35.0 |
| 7 | BTC  | Moderate | 2.34 | -31.6 |
| 8 | TRX  | Moderate | 1.36 |  +4.7 |
| 9 | USDC | Very low | 0.03 |   0.0 |
| 10 | USDT | Very low | 0.03 |  +0.1 |

## What it shows (for the report and the presentation)
1. **Stable vs volatile:** the two stablecoins move about 0.03 % a day. The other eight move 45 to 130 times more (1.36 % to 3.89 %). This is the contrast the dashboard teaches.
2. **Risk was not rewarded in this period:** all five "High" coins lost 42 to 59 %. More daily movement went with bigger losses. This is one period and 10 coins, so it is an observation and not a rule.
3. **Only TRX gained** (+4.7 %), with a moderate-to-low daily move.
4. **Even "Moderate" can hurt:** BTC and BNB lost about a third of their value.

## Caveats to state honestly
- Past performance only; not financial advice.
- Thresholds for the risk labels are my own choice and can be changed.
- Price change is measured over the dashboard window, not exactly 12 months.
