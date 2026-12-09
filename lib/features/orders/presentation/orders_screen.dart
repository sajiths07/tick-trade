import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/loading_state.dart';

/// Order history tab (implemented later).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => const LoadingState(message: 'Orders');
}
