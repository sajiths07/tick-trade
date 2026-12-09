import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tick_trade/core/utils/decimal_utils.dart';
import 'package:tick_trade/core/utils/money_format.dart';

void main() {
  group('decimal math', () {
    test('3 x 1234.55 = 3703.65 exactly', () {
      final result = moneyTimesQty(Decimal.parse('1234.55'), 3);
      expect(result, Decimal.parse('3703.65'));
    });

    test('repeated 0.1 additions stay exact', () {
      var sum = Decimal.zero;
      for (var i = 0; i < 10; i++) {
        sum += Decimal.parse('0.1');
      }
      expect(sum, Decimal.one);
      expect(roundHalfUp(sum), Decimal.parse('1.00'));
    });

    test('half-up rounding at 2dp', () {
      expect(roundHalfUp(Decimal.parse('1.234')), Decimal.parse('1.23'));
      expect(roundHalfUp(Decimal.parse('1.235')), Decimal.parse('1.24'));
      expect(roundHalfUp(Decimal.parse('1.225')), Decimal.parse('1.23'));
    });

    test('moneyDivide rounds half-up', () {
      expect(
        moneyDivide(Decimal.parse('10'), Decimal.parse('3')),
        Decimal.parse('3.33'),
      );
    });

    test('snapToTick snaps to 0.05', () {
      expect(
        snapToTick(Decimal.parse('100.02'), Decimal.parse('0.05')),
        Decimal.parse('100.00'),
      );
      expect(
        snapToTick(Decimal.parse('100.03'), Decimal.parse('0.05')),
        Decimal.parse('100.05'),
      );
    });

    test('tryParseDecimal handles bad input', () {
      expect(tryParseDecimal(null), isNull);
      expect(tryParseDecimal(''), isNull);
      expect(tryParseDecimal('abc'), isNull);
      expect(tryParseDecimal('12.50'), Decimal.parse('12.50'));
    });
  });

  group('money format', () {
    test('formats INR with Indian grouping', () {
      expect(formatInr(Decimal.parse('123456.75')), '₹1,23,456.75');
      expect(formatInr(Decimal.parse('1000000')), '₹10,00,000.00');
    });

    test('formats signed percent', () {
      expect(formatPercent(Decimal.parse('1.25')), '+1.25%');
      expect(formatPercent(Decimal.parse('-0.50')), '-0.50%');
    });
  });
}
