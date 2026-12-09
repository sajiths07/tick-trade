import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/app.dart';

void main() {
  testWidgets('TickTradeApp builds', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TickTradeApp()));
    expect(find.text('TickTrade'), findsWidgets);
  });
}
