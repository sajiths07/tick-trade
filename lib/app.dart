import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/money_format.dart';
import 'features/debug/presentation/feed_settings_sheet.dart';
import 'features/holdings/presentation/holdings_screen.dart';
import 'features/market/presentation/market_screen.dart';
import 'features/orders/presentation/orders_screen.dart';
import 'features/shell/shell_tab_provider.dart';
import 'features/wallet/providers/wallet_providers.dart';
import 'features/watchlist/presentation/watchlist_screen.dart';
import 'services/market_feed/quote_providers.dart';

/// Root MaterialApp for TickTrade.
class TickTradeApp extends ConsumerWidget {
  const TickTradeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep feed rate binder alive for the app lifetime.
    ref.watch(tickRateBinderProvider);
    ref.watch(marketFeedProvider);

    return MaterialApp(
      title: 'TickTrade',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const AppShell(),
    );
  }
}

/// Bottom-navigation shell with wallet balance in the app bar.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const _titles = ['Market', 'Watchlists', 'Holdings', 'Orders'];

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(shellTabIndexProvider);
    final wallet = ref.watch(walletBalanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[index]),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Semantics(
                label: 'Wallet balance',
                child: Text(
                  wallet.when(
                    data: formatInr,
                    loading: () => '…',
                    error: (error, stackTrace) => '—',
                  ),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Feed settings',
            icon: const Icon(Icons.speed),
            onPressed: () => showFeedSettingsSheet(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: index,
        children: const [
          MarketScreen(),
          WatchlistScreen(),
          HoldingsScreen(),
          OrdersScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          ref.read(shellTabIndexProvider.notifier).state = i;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Watchlists',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
