import 'package:material_ui/material_ui.dart';

/// Root MaterialApp for TickTrade. Shell and theme arrive in later phases.
class TickTradeApp extends StatelessWidget {
  const TickTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TickTrade',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('TickTrade')),
        body: const Center(child: Text('TickTrade')),
      ),
    );
  }
}
