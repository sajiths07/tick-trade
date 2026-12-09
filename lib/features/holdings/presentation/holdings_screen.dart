import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/loading_state.dart';

/// Holdings tab (implemented in the holdings feature phase).
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const LoadingState(message: 'Holdings');
}
