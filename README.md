# Tick Trade

A production-style **Flutter** mock trading app with a continuous local market-data feed — **no backend, no API keys, no extra native setup**.

Built for the interview assignment: Watchlists · Live Prices · Buy/Sell Ticket · Holdings.

<p align="center">
  <img src="assets/app_logo.png" alt="Tick Trade logo" width="180" />
</p>

```bash
flutter pub get && flutter run
```

That is the complete setup.

---

## Table of contents

- [Quick start](#quick-start)
- [What you get](#what-you-get)
- [Stocks and wallet](#stocks-and-wallet)
- [Features](#features)
- [Architecture](#architecture)
- [Mock market feed](#mock-market-feed)
- [Persistence](#persistence)
- [Project structure](#project-structure)
- [Tests](#tests)
- [Walkthrough video](#walkthrough-video)
- [Tech stack](#tech-stack)
- [Known limitations](#known-limitations)

---

## Quick start

### Prerequisites

- Flutter **stable** (`flutter --version`)
- A device or emulator (Android / Windows / Chrome / Edge)

### Run

```bash
git clone https://github.com/sajiths07/tick-trade.git
cd tick-trade
flutter pub get
flutter run
```

Optional targets:

```bash
flutter run -d emulator-5554   # Android
flutter run -d windows         # Desktop
flutter run -d chrome          # Web
```

Verify:

```bash
flutter analyze
flutter test
```

---

## What you get

| Tab | Purpose |
|---|---|
| **Market** | Live board for all 10 stocks (avatar, LTP, change %, flash on tick) |
| **Watchlists** | Multiple lists — create, rename, delete, add, reorder, remove |
| **Holdings** | Portfolio with live P&L, sorting, aggregate summary |
| **Orders** | Filled order history (newest first) |

Also included:

- Configurable feed tick rate (Normal to Extreme) from the app-bar **speed** icon
- Buy/Sell ticket with live LTP, validation, confirmation
- Simulated candlestick chart (tap stock name on the ticket)
- Wallet starting at **Rs 10,00,000.00**
- Local persistence across restarts

---

## Stocks and wallet

| Symbol | Company | Seed previous close (INR) |
|---|---|---:|
| RELIANCE | Reliance Industries | 2900.00 |
| TCS | Tata Consultancy Services | 4100.00 |
| INFY | Infosys | 1850.00 |
| HDFCBANK | HDFC Bank | 1650.00 |
| ICICIBANK | ICICI Bank | 1250.00 |
| SBIN | State Bank of India | 820.00 |
| ITC | ITC Limited | 470.00 |
| LT | Larsen and Toubro | 3600.00 |
| BHARTIARTL | Bharti Airtel | 1600.00 |
| AXISBANK | Axis Bank | 1180.00 |

Seed data: `lib/core/constants/stocks.dart`  
Starting wallet: `lib/core/constants/app_constants.dart`

---

## Features

### 1. Watchlists

- Create / rename / delete multiple watchlists
- Add stocks via multi-select picker (search + live LTP)
- Drag to reorder — `ValueKey(symbol)` keeps live bindings correct
- Remove with confirm + Undo snackbar
- Empty states for no lists / empty list
- Persist lists and order across restarts
- Tap row opens Buy/Sell ticket pre-filled

**Code:** `lib/features/watchlist/`

### 2. Live prices (Market)

- Continuous mock feed for all 10 symbols
- Row shows avatar, symbol, company, LTP, absolute change, change %
- Brief **green / red flash** on each up / down tick
- Day-change colour vs previous close
- Sortable board headers (symbol / LTP / change %)
- Live breadth strip (advancers / decliners / ticks per sec)
- Configurable rate; UI stays smooth under stress
- Single feed powers Market, Watchlist, Ticket, Holdings

**Code:** `lib/features/market/` · `lib/services/market_feed/` · `lib/shared/widgets/price_cell.dart`

### 3. Buy / Sell ticket

- Opens pre-filled from Market, Watchlist, or Holdings
- Live LTP + projected order value
- Buy checks wallet; Sell checks shares held
- Inline validation (empty / zero / over-balance / oversell)
- Submit at **current LTP**; Decimal-safe money math
- Confirmation screen; wallet + holdings + orders update atomically
- Tap stock header opens candlestick chart; chart Buy/Sell returns to ticket

**Code:** `lib/features/ticket/` · `lib/features/chart/`

### 4. Holdings

- Qty, avg cost, LTP, current value, P&L (INR and %)
- Live updates as ticks arrive (per-symbol rebuilds)
- Sort by P&L (default desc), symbol, or current value
- Aggregate summary equals sum of rows at any moment
- Sell-to-zero removes the holding
- Persist across restarts

**Code:** `lib/features/holdings/`

---

## Architecture

Feature-first layout. Dependencies point **inward**:

```
presentation → providers → domain → data
```

| Layer | Responsibility |
|---|---|
| **Presentation** | Screens / rows / dialogs only |
| **Providers** | Riverpod wiring, no business rules |
| **Domain** | Pure Dart — validators, P&L, order executor |
| **Data** | Repository interfaces + SharedPreferences impls |
| **Services** | App-lifetime mock MarketFeed |

Widgets never touch storage or invent money math.  
Cross-feature navigation goes through `lib/shared/navigation/`.

---

## Mock market feed

| Behaviour | Detail |
|---|---|
| Model | Random walk + mean reversion around previous close |
| Batching | Ticks buffered; flushed about every 50 ms |
| Consumers | Per-symbol `quoteProvider` + `select` for minimal rebuilds |
| Rate | App-bar presets: 1 / 3 / 5 / 20 ticks per sec per stock |
| Flash | `PriceCell` ~420 ms green (up) / red (down) on new sequence |

Config: `lib/services/market_feed/feed_config.dart`

---

## Persistence

| Data | Store |
|---|---|
| Watchlists + symbol order | SharedPreferences (JSON) |
| Wallet balance | SharedPreferences |
| Holdings | SharedPreferences |
| Orders | SharedPreferences |

Corrupt or missing payloads fall back to safe defaults (seeded wallet + default watchlist).

---

## Project structure

```
lib/
├── main.dart
├── app.dart                      # Shell, tabs, wallet app bar
├── core/
│   ├── constants/                # Stocks, wallet seed
│   ├── theme/                    # Light/dark + price colours
│   ├── utils/                    # Decimal + INR formatting
│   └── errors/
├── shared/
│   ├── models/                   # Quote, Stock, enums
│   ├── widgets/                  # PriceCell, avatar, board header
│   └── navigation/               # openTicket / openChart
├── services/market_feed/         # MarketFeed + quote providers
└── features/
    ├── market/                   # Live board + sort
    ├── watchlist/                # Multi-list CRUD
    ├── ticket/                   # Buy/Sell + confirmation
    ├── chart/                    # Simulated candles
    ├── holdings/                 # Portfolio + P&L
    ├── orders/                   # Order history
    ├── wallet/
    ├── debug/                    # Feed settings sheet
    └── shell/
```

---

## Tests

```bash
flutter test
flutter analyze
```

Covered areas:

- Decimal / money helpers
- Market feed batching and tick-rate changes
- Watchlist repository + widget flows
- Order validators + executor (buy / sell / oversell / balance)
- Holdings P&L summary
- Ticket inline validation
- Candle history stability (live candle only updates on tick)

---

## Walkthrough video

Record a short Loom / screen recording for submission. Suggested checklist:

1. Market live ticks + green/red flash
2. Feed settings to Stress — scroll stays smooth
3. Watchlist create / add / reorder / remove / persist
4. Buy ticket — validation — successful fill
5. Holdings live P&L + sort
6. Sell (including oversell blocked)
7. Orders history
8. Cold restart — wallet / holdings / watchlists restored

**Assets in repo**

| File | Use |
|---|---|
| [submission/TickTrade_Full_UI_Walkthrough.mp4](submission/TickTrade_Full_UI_Walkthrough.mp4) | Market + Watchlists oriented capture |
| [submission/TickTrade_Trade_Holdings_Orders.mp4](submission/TickTrade_Trade_Holdings_Orders.mp4) | Buy / Holdings / Sell / Orders oriented capture |
| [submission/FULL_UI_VOICE_SCRIPT.txt](submission/FULL_UI_VOICE_SCRIPT.txt) | Narration for full UI |
| [submission/TRADE_HOLDINGS_ORDERS_VOICE_SCRIPT.txt](submission/TRADE_HOLDINGS_ORDERS_VOICE_SCRIPT.txt) | Narration for trade flow |
| [submission/WALKTHROUGH_SCRIPT.md](submission/WALKTHROUGH_SCRIPT.md) | Detailed Loom outline |

Upload the final video to Loom / Drive and attach the link with this public repo.

---

## Tech stack

| Concern | Choice |
|---|---|
| UI | Flutter (stable), Material 3 |
| State | flutter_riverpod (no codegen) |
| Money | decimal + intl (en_IN) |
| Identity | uuid |
| Storage | shared_preferences |
| Icons | flutter_launcher_icons from assets/app_logo.png |

---

## Known limitations

- Mock feed only — not a real exchange
- Market orders only (no limits / stops)
- Device-local persistence only
- Extreme tick rate is for UI stress testing

---

## License

Assignment / portfolio use. No warranty.