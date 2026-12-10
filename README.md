# TickTrade

Mock trading app built with **Flutter (stable)**.  
Implements the 4 assignment features with a local mock market-data feed — **no backend, no API keys, no extra native setup**.

```bash
flutter pub get && flutter run
```

---

## Interactive setup (end-to-end)

### 0. Prerequisites
- Flutter **stable** channel (`flutter --version`)
- A device/emulator (Android / Windows / Chrome)

### 1. Install & run
```bash
git clone <your-public-repo-url>
cd tick_trade
flutter pub get
flutter run
```

That is the full setup. Nothing else is required.

### 2. First launch checklist
| UI area | What you should see |
|---|---|
| App bar | Wallet **₹10,00,000.00** + **speed** (feed settings) icon |
| **Market** tab | All **10** stocks updating live |
| Price flash | On each tick, the row briefly flashes **green (up)** or **red (down)** |
| Text color | Green / red / grey from day change vs previous close (▲ / ▼ / •) |
| Bottom nav | Market · Watchlists · Holdings · Orders |

### 3. Change tick rate (stress the feed)
1. Tap the **speed** icon in the app bar  
2. Pick a preset:
   - **Normal** — 1 tick/sec/stock  
   - **Fast** — 3/sec/stock  
   - **Stress** — 5/sec/stock (~50+/sec overall)  
   - **Extreme** — 20/sec/stock  
3. Watch the live **ticks/sec** counter  
4. Confirm Market / Watchlists / Holdings stay smooth  

Default constant: `defaultTicksPerSecondPerStock` in  
`lib/services/market_feed/feed_config.dart`

### 4. Feature walkthrough (interactive)

#### Feature 1 — Watchlists
1. Open **Watchlists**  
2. Tap **+** → create a watchlist (name validation: non-empty, unique, max length)  
3. Tap **Add stocks** → multi-select from the 10 names → Add  
4. Drag with the handle to **reorder** (live price stays on the correct symbol)  
5. Tap **X** or swipe → **confirmation dialog** → remove → **Undo** snackbar  
6. Manage (⋯): rename / delete (delete asks for confirmation)  
7. Tap a row → **Buy/Sell ticket** opens pre-filled  
8. Kill the app and relaunch → watchlists & order of stocks restore  

#### Feature 2 — Live Prices (Market)
1. Stay on **Market**  
2. Confirm each row: **symbol, company, LTP, change, change %**  
3. Confirm **flash**:
   - Price moves **up** → brief **green** flash  
   - Price moves **down** → brief **red** flash  
4. Scroll while ticks arrive → list stays smooth  
5. Raise tick rate to **Stress/Extreme** → no freeze  
6. Switch to another tab and back → prices are **current** (not stale)  

#### Feature 3 — Buy/Sell ticket
1. From Market / Watchlist / Holdings, tap a stock  
2. Toggle **Buy / Sell**, enter quantity (digits only)  
3. Watch **live LTP** and **projected order value** update with ticks  
4. Try invalid qty (empty / 0) → inline error, submit disabled  
5. Buy more than wallet → “Insufficient balance…”  
6. Sell more than held → “You hold only N shares”  
7. Place a valid Buy → confirmation (price, value, new wallet, order id)  
8. **Done** or **View holdings**  
9. Orders tab shows history (newest first); wallet persists after restart  

#### Feature 4 — Holdings
1. After buys, open **Holdings**  
2. Summary card: invested, current value, total P&L (₹ and %)  
3. Each row: qty, avg cost, LTP, value, P&L — updates live  
4. Sort: **P&L** (default desc) / Symbol / Value; toggle asc/desc  
5. Sell quantity to zero → row disappears  
6. Summary always equals the sum of row values  

---

## Stocks

| Symbol | Company | Seed previous close (INR) |
|---|---|---|
| RELIANCE | Reliance Industries | 2900.00 |
| TCS | Tata Consultancy Services | 4100.00 |
| INFY | Infosys | 1850.00 |
| HDFCBANK | HDFC Bank | 1650.00 |
| ICICIBANK | ICICI Bank | 1250.00 |
| SBIN | State Bank of India | 820.00 |
| ITC | ITC Limited | 470.00 |
| LT | Larsen & Toubro | 3600.00 |
| BHARTIARTL | Bharti Airtel | 1600.00 |
| AXISBANK | Axis Bank | 1180.00 |

Starting wallet: **₹10,00,000.00**

---

## Features (assignment mapping)

1. **Watchlists** — create / rename / delete, picker, drag reorder, remove + confirm + undo, live prices, persistence, ticket on tap  
2. **Live Prices** — continuous mock feed, configurable rate, **green/red flash on up/down ticks**, smooth under stress, single source of truth  
3. **Buy/Sell ticket** — live LTP, Decimal order value, balance/holdings validation, atomic fill, confirmation, persisted wallet & orders  
4. **Holdings** — live P&L, sortable, aggregate summary = sum of rows, persistence  

---

## Price flash (assignment requirement)

As specified for Live Prices:

- Each cell listens only to its own `quoteProvider(symbol)`  
- On a new tick sequence, `PriceCell` runs a short (~420 ms) background flash  
- **Up tick** → green flash  
- **Down tick** → red flash  
- Flash direction follows the **last tick move** (`PriceDirection`)  
- Persistent LTP / change text color follows **day change vs previousClose** (with ▲ / ▼), so colour is not the only signal  

Implementation: `lib/shared/widgets/price_cell.dart`  
Feed (batched, app-lifetime): `lib/services/market_feed/`

---

## Architecture

Feature-first; dependencies point inward:

`presentation → providers → domain → data`

- Widgets never touch storage or do money math  
- Domain is plain Dart (unit-tested, no Flutter imports)  
- Cross-feature access via providers / shared / services only  
- Mock feed in `services/market_feed/` — used by Market, Watchlist, Ticket, Holdings  

```
lib/
├── main.dart / app.dart
├── core/                 # constants, theme, decimal utils, failures
├── shared/               # models, PriceCell (with flash), empty/error/loading
├── services/market_feed/ # MarketFeed + quote providers (single price source)
└── features/
    ├── market/ watchlist/ ticket/ holdings/ orders/ wallet/ debug/ shell/
```

---

## Key design decisions

| Topic | Choice |
|---|---|
| State | `flutter_riverpod` (no codegen), per-symbol `family` + `select` |
| Money | `decimal` everywhere; persist as strings; `intl` `en_IN` + ₹ |
| Feed | Random walk + mean reversion; buffer; flush ~50 ms; live tick-rate presets |
| Flash | Per-cell `AnimationController`; green up / red down on tick |
| Persistence | `shared_preferences` + JSON behind repository interfaces; corrupt → defaults |

---

## Tests

```bash
flutter test
flutter analyze
```

Covers decimal math, feed batching / rate change, watchlist persistence + widgets, order validators / executor, holdings P&L summary, ticket inline errors.

---

## Walkthrough video script (Loom / screen recording)

Record this checklist for submission:

1. **Launch** — wallet ₹10,00,000.00; Market ticking  
2. **Flash** — point out green flash on up ticks and red flash on down ticks  
3. **Stress feed** — speed icon → Stress/Extreme; scroll remains smooth; leave & return → prices current  
4. **Watchlist** — create, rename, add, reorder, remove with confirm + Undo, empty state; restart → restored  
5. **Same stock, two lists** — identical live prices  
6. **Buy ticket** — live LTP/value; over-balance error; successful buy → confirmation  
7. **Sell** — oversell error; sell-to-zero removes holding  
8. **Holdings** — live P&L, sort controls, summary = row sum  
9. **Orders** — newest first  
10. **Cold restart** — wallet, holdings, orders, watchlists persist  

---

## Known limitations

- Mock feed only (not a real exchange)  
- Market orders only  
- Local device persistence only  
- Extreme tick rate is for UI stress testing  

---

## Commit history

Conventional commits covering setup → models/utils → feed → persistence → shell → market → watchlist → trading domain → ticket → holdings → orders → UI/flash/README polish.
#   t i c k - t r a d e  
 