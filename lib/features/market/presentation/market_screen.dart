import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/loading_state.dart';

/// Live prices overview (implemented in the market feature phase).
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) => const LoadingState(message: 'Market');
}
