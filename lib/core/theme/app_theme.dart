import 'package:material_ui/material_ui.dart';

import 'price_colors.dart';

/// Material 3 themes with tabular numerals for dense price grids.
abstract final class AppTheme {
  static const _seed = Color(0xFF0F766E);

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: const Color(0xFF0B1220),
      surfaceContainerHighest: const Color(0xFF151D2E),
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1220),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Color(0xFF0B1220),
      ),
      dividerTheme: const DividerThemeData(space: 1, thickness: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
    return _withTabular(base).copyWith(extensions: const [_PriceTheme.dark]);
  }

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.light,
      ),
    );
    return _withTabular(base).copyWith(extensions: const [_PriceTheme.light]);
  }

  static ThemeData _withTabular(ThemeData base) {
    final tabular = [const FontFeature.tabularFigures()];
    TextStyle? withTabular(TextStyle? style) =>
        style?.copyWith(fontFeatures: tabular);

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        bodyLarge: withTabular(base.textTheme.bodyLarge),
        bodyMedium: withTabular(base.textTheme.bodyMedium),
        bodySmall: withTabular(base.textTheme.bodySmall),
        titleLarge: withTabular(base.textTheme.titleLarge),
        titleMedium: withTabular(base.textTheme.titleMedium),
        titleSmall: withTabular(base.textTheme.titleSmall),
        labelLarge: withTabular(base.textTheme.labelLarge),
        labelMedium: withTabular(base.textTheme.labelMedium),
        labelSmall: withTabular(base.textTheme.labelSmall),
      ),
    );
  }
}

/// Theme extension exposing up/down/flat colors.
class _PriceTheme extends ThemeExtension<_PriceTheme> {
  const _PriceTheme({required this.up, required this.down, required this.flat});

  final Color up;
  final Color down;
  final Color flat;

  static const dark = _PriceTheme(
    up: PriceColors.up,
    down: PriceColors.down,
    flat: PriceColors.flat,
  );

  static const light = _PriceTheme(
    up: PriceColors.up,
    down: PriceColors.down,
    flat: PriceColors.flat,
  );

  @override
  ThemeExtension<_PriceTheme> copyWith({Color? up, Color? down, Color? flat}) {
    return _PriceTheme(
      up: up ?? this.up,
      down: down ?? this.down,
      flat: flat ?? this.flat,
    );
  }

  @override
  ThemeExtension<_PriceTheme> lerp(
    covariant ThemeExtension<_PriceTheme>? other,
    double t,
  ) {
    if (other is! _PriceTheme) return this;
    return _PriceTheme(
      up: Color.lerp(up, other.up, t)!,
      down: Color.lerp(down, other.down, t)!,
      flat: Color.lerp(flat, other.flat, t)!,
    );
  }
}
