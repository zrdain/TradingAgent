# Robinhood Day-Trading Agent

Screens volatile stocks (≥5% intraday range on most days), predicts today's low/high from
history, buys near the predicted low, sells at the predicted high, with a stop-loss,
daily loss cap, trade cap, and forced flat before close.

```
pip install -r requirements.txt
python main.py screen          # list candidates
python main.py run --paper     # PAPER trading (simulated)
python main.py mcp-login       # OAuth in browser for https://agent.robinhood.com/mcp/trading
python main.py mcp-tools       # list the server's tools
python main.py run             # LIVE, real orders (default; asks for confirmation); brokers set by stock_broker / crypto_broker in agent/config.py
                               # ("mcp" default; "robin_stocks" needs RH_USERNAME/RH_PASSWORD[/RH_TOTP_SECRET])
pytest
python server.py --paper     # HTTPS server (self-signed cert in certs/) for the Android app (../robinhood-day-agent-android); omit --paper for LIVE
```

## Crypto
Stocks trade 9:30am–3:55pm ET, with no new buys after 2:00pm ET (`stock_buy_cutoff`); open positions in profit are sold from 3:45pm ET (`stock_profit_exit`) and everything is closed out by 3:55pm. Crypto (`crypto_universe`,
Yahoo-style `BTC-USD` names) trades 14:00–23:59 ET every day (`crypto_start`), concurrently with stocks, and is
closed at 23:59. Stocks and crypto track their own daily loss/trade caps. Market holidays are
not detected. Toggle with `trade_stocks` / `trade_crypto`. The MCP broker uses the account the server marks
`agentic_allowed` and requires trade approvals to be OFF in the Robinhood app.

## Predictions and polling
Each session, screened symbols are approved only if the predicted low→high gain is at least 3.5%
(`min_expected_gain_pct`). While trading, every 10 minutes (`prediction_refresh_minutes`) the buy/sell levels of
approved symbols are re-predicted from the latest data; symbols that fall below the minimum are dropped unless a
position is open. Prices are polled every 30 seconds (`poll_seconds`).

## Read before going live
- No method reliably predicts daily lows/highs. This heuristic can and will lose money.
- Robinhood has no official stock-trading API; `robin_stocks` is unofficial and may
  violate Robinhood's ToS or break. Accounts under $25k are limited by the pattern day trader rule.
- Paper trade for weeks first. Tune `agent/config.py`. Never use money you can't lose.
