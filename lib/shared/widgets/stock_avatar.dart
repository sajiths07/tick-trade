import 'package:material_ui/material_ui.dart';

/// Colored initials avatar for a stock symbol (TradingView-style).
class StockAvatar extends StatelessWidget {
  const StockAvatar({
    super.key,
    required this.symbol,
    this.size = 40,
  });

  final String symbol;
  final double size;

  static const _palette = <Color>[
    Color(0xFF0D9488),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFF0891B2),
    Color(0xFF4F46E5),
    Color(0xFF059669),
  ];

  Color get _color {
    var hash = 0;
    for (final c in symbol.codeUnits) {
      hash = (hash + c * 31) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  String get _initials {
    final clean = symbol.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (clean.isEmpty) return '?';
    if (clean.length == 1) return clean.toUpperCase();
    return clean.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = _color;
    return Semantics(
      label: '$symbol avatar',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              bg,
              Color.lerp(bg, Colors.black, 0.28)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.28),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.34,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}
