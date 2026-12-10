import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/price_colors.dart';
import '../domain/candle.dart';

/// Custom-painted TradingView-style candlestick chart.
class CandleChart extends StatelessWidget {
  const CandleChart({
    super.key,
    required this.candles,
  });

  final List<Candle> candles;

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) {
      return const Center(child: Text('No chart data'));
    }

    return CustomPaint(
      painter: _CandlePainter(
        candles: candles,
        gridColor: Theme.of(context).colorScheme.outlineVariant.withValues(
          alpha: 0.35,
        ),
        labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 10,
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({
    required this.candles,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<Candle> candles;
  final Color gridColor;
  final TextStyle? labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    const leftPad = 8.0;
    const rightPad = 56.0;
    const topPad = 12.0;
    const bottomPad = 16.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    if (chartW <= 0 || chartH <= 0) return;

    var minP = candles.first.low.toDouble();
    var maxP = candles.first.high.toDouble();
    for (final c in candles) {
      final low = c.low.toDouble();
      final high = c.high.toDouble();
      if (low < minP) minP = low;
      if (high > maxP) maxP = high;
    }
    final span = maxP - minP;
    final pad = span <= 0 ? 1.0 : span * 0.08;
    minP -= pad;
    maxP += pad;
    final range = maxP - minP;
    if (range <= 0) return;

    double yFor(Decimal price) {
      final t = (maxP - price.toDouble()) / range;
      return topPad + t * chartH;
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = topPad + chartH * (i / 4);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final price = maxP - range * (i / 4);
      final tp = TextPainter(
        text: TextSpan(
          text: price.toStringAsFixed(2),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rightPad - 4);
      tp.paint(canvas, Offset(leftPad + chartW + 6, y - tp.height / 2));
    }

    final slot = chartW / candles.length;
    final bodyW = (slot * 0.62).clamp(2.0, 14.0);

    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final cx = leftPad + slot * i + slot / 2;
      final yHigh = yFor(c.high);
      final yLow = yFor(c.low);
      final yOpen = yFor(c.open);
      final yClose = yFor(c.close);
      final color = c.isBullish ? PriceColors.up : PriceColors.down;
      final wick = Paint()
        ..color = color
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(cx, yHigh), Offset(cx, yLow), wick);

      final top = yOpen < yClose ? yOpen : yClose;
      final bottom = yOpen < yClose ? yClose : yOpen;
      final bodyH = (bottom - top).clamp(1.2, chartH);
      final bodyPaint = Paint()..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, top + bodyH / 2),
            width: bodyW,
            height: bodyH,
          ),
          const Radius.circular(1.5),
        ),
        bodyPaint,
      );
    }

    final last = candles.last.close;
    final yLast = yFor(last);
    final dash = Paint()
      ..color = PriceColors.flat.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    const dashW = 5.0;
    var x = leftPad;
    while (x < leftPad + chartW) {
      canvas.drawLine(Offset(x, yLast), Offset(x + dashW, yLast), dash);
      x += dashW * 2;
    }
  }

  @override
  bool shouldRepaint(covariant _CandlePainter oldDelegate) {
    return oldDelegate.candles != candles;
  }
}
