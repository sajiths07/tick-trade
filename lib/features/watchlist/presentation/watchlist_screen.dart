import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/loading_state.dart';

/// Watchlists tab (implemented in the watchlist feature phase).
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const LoadingState(message: 'Watchlists');
}
