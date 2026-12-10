import 'package:material_ui/material_ui.dart';

import '../models/quote_sort.dart';

/// Two-column TradingView-style board header: SYMBOL | LAST / CHG.
///
/// Optional taps turn headers into sort toggles.
class QuoteBoardHeader extends StatelessWidget {
  const QuoteBoardHeader({
    super.key,
    this.symbolLabel = 'SYMBOL',
    this.priceLabel = 'LAST / CHG',
    this.onSymbolTap,
    this.onPriceTap,
    this.onChangeTap,
    this.activeField,
    this.ascending = true,
    this.leading,
    this.trailing,
  });

  final String symbolLabel;
  final String priceLabel;
  final VoidCallback? onSymbolTap;
  final VoidCallback? onPriceTap;
  final VoidCallback? onChangeTap;
  final QuoteSortField? activeField;
  final bool ascending;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final primary = Theme.of(context).colorScheme.primary;
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
    );

    Widget header({
      required String text,
      VoidCallback? onTap,
      QuoteSortField? field,
      TextAlign align = TextAlign.left,
    }) {
      final isActive = field != null && field == activeField;
      final label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: style?.copyWith(color: isActive ? primary : muted),
          ),
          if (isActive) ...[
            const SizedBox(width: 2),
            Icon(
              ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 12,
              color: primary,
            ),
          ],
        ],
      );

      final child = align == TextAlign.right
          ? Align(alignment: Alignment.centerRight, child: label)
          : Align(alignment: Alignment.centerLeft, child: label);

      if (onTap == null) return child;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: child,
        ),
      );
    }

    // Right header cycles LTP ↔ change% when change tap is provided.
    void onRightTap() {
      if (activeField == QuoteSortField.ltp && onChangeTap != null) {
        onChangeTap!();
      } else if (activeField == QuoteSortField.changePercent &&
          onPriceTap != null) {
        onPriceTap!();
      } else if (onPriceTap != null) {
        onPriceTap!();
      } else {
        onChangeTap?.call();
      }
    }

    final rightActive =
        activeField == QuoteSortField.ltp ||
        activeField == QuoteSortField.changePercent;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 4)],
          Expanded(
            child: header(
              text: symbolLabel,
              onTap: onSymbolTap,
              field: QuoteSortField.symbol,
            ),
          ),
          header(
            text: rightActive && activeField == QuoteSortField.changePercent
                ? 'CHG %'
                : priceLabel,
            onTap: (onPriceTap != null || onChangeTap != null)
                ? onRightTap
                : null,
            field: rightActive ? activeField : QuoteSortField.ltp,
            align: TextAlign.right,
          ),
          ?trailing,
        ],
      ),
    );
  }
}
