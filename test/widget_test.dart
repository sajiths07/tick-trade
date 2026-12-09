import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tick_trade/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TickTradeApp builds shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TickTradeApp()));
    await tester.pump();
    expect(find.text('Market'), findsWidgets);
  });
}
