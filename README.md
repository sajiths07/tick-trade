# TickTrade

Production-quality **mock trading app** built with Flutter (stable). Live prices come from an in-app mock market feed — no backend, no API keys, no native config beyond a normal Flutter project.

```bash
flutter pub get && flutter run
```

## Features

1. **Watchlists** — multiple named lists, add/reorder/remove stocks, persist across restarts, live prices, open ticket on tap
2. **Market** — dense live board for 10 NSE names with green/red flash on ticks
3. **Buy/Sell ticket** — market orders at submit-time LTP, Decimal money math, wallet + holdings checks, confirmation
4. **Holdings** — live P&L rows, throttled re-sort, aggregate summary that equals the sum of rows
5. **Orders** — newest-first history
6. **Debug feed settings** — Normal / Fast / Stress / Extreme tick rates + ticks/sec counter (speed icon in the app bar)

## Stocks

RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK — seeded with realistic INR previous closes.

Wallet starts at **₹10,00,000.00**.

## Architecture

Feature-first layout with layers inside each feature. Dependencies point inward:

`presentation → providers → domain → data`

- Widgets never touch storage or do money math
- Domain is plain Dart (no Flutter imports) and unit-tested
- Features do not import each other’s internals; shared types live in `shared/`, `core/`, or `services/`
- The mock feed lives in `services/market_feed/` because every feature consumes it

```
lib/
├── main.dart
├── app.dart
├── core/            # constants, theme, decimal/money utils, typed failures
├── shared/          # Stock/Quote/enums, PriceCell, empty/error/loading, navigation
├── services/
│   └── market_feed/ # MarketFeed, feed_config, quote providers
└── features/
    ├── market/
    ├── watchlist/
    ├── ticket/
    ├── holdings/
    ├── orders/
    ├── wallet/
    ├── debug/
    └── shell/
```

`test/` mirrors the important `lib/` areas (feed, watchlist, ticket domain, holdings domain, decimal utils, widget tests).

## Key design decisions

### Riverpod (no codegen)

Per-symbol `quoteProvider(symbol)` family plus `select` so only cells for a changed symbol rebuild. Holdings/wallet/orders are `StateNotifier`s backed by repository interfaces.

### Decimal for all money

The `decimal` package is used for prices, order value, averages, and P&L. Values are persisted as strings. Display uses `intl` `en_IN` with the ₹ symbol. Rounding is half-up to 2dp only at defined points (`roundHalfUp` / `moneyTimesQty` / weighted average).

### Feed batching

`MarketFeed` generates a random-walk tick stream (tick size ₹0.05, floor, mild mean reversion) but **buffers** updates and flushes at most every ~50ms. Listeners see one batch of changed symbols per flush — not hundreds of `notifyListeners` per second. Tick rate presets apply live via `setTicksPerSecondPerStock`.

### Persistence

`shared_preferences` + JSON behind abstract repositories. Corrupt or missing data falls back to defaults (seed watchlist, starting wallet, empty holdings/orders) without crashing.

## How to run

```bash
flutter pub get
flutter run
```

Tests:

```bash
flutter test
flutter analyze
```

## Changing the tick rate

Tap the **speed** icon in the app bar → choose Normal (1/sec/stock), Fast (3), Stress (5), or Extreme (20). The sheet also shows a live aggregate ticks/sec counter. The default constant is `defaultTicksPerSecondPerStock` in `lib/services/market_feed/feed_config.dart`.

## Known limitations

- Mock feed only — not connected to a real exchange
- Market orders only (no limit/stop)
- Single device local persistence (no sync/accounts)
- “View holdings” switches to the Holdings tab; there is no deep-link router beyond that
- Extreme tick rate is for stress testing UI batching; battery/CPU cost is expected

## Walkthrough video script

Use this checklist for the Loom / screen recording:

1. **Launch** — dark Material 3 shell, wallet ₹10,00,000.00 in the app bar, Market tab ticking
2. **Feed stress** — open feed settings → Stress/Extreme → confirm list stays smooth; navigate away and back → prices current
3. **Watchlist** — create a list, rename, add stocks via picker, reorder with drag handle, remove with undo, empty state CTA; kill and relaunch → data restored
4. **Same symbol, two lists** — add TCS to two watchlists → identical live prices
5. **Ticket from Market** — tap a row → live LTP + projected value update; try qty that blows the wallet → inline error, submit disabled; buy a small qty → confirmation → Done
6. **Sell validation** — open ticket for a held name, sell more than held → inline error; sell to zero → holding disappears
7. **Holdings** — summary matches row sum; sort by P&L / symbol / value; P&L flashes with ticks; sell-to-zero removes row
8. **Orders** — history newest first; empty state before first trade
9. **Restart persistence** — wallet, holdings, orders, watchlists survive a cold start

## Commit history

Conventional commits from setup → core → feed → persistence → shell → market → watchlist → trading domain → ticket → holdings → orders → polish/README.
