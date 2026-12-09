import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/decimal_utils.dart';
import '../data/holding.dart';

/// Per-row P&L snapshot for a holding at a given LTP.
class HoldingPnl extends Equatable {
  const HoldingPnl({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
    required this.ltp,
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
  });

  final String symbol;
  final int quantity;
  final Decimal avgCost;
  final Decimal ltp;
  final Decimal invested;
  final Decimal currentValue;
  final Decimal pnl;
  final Decimal pnlPercent;

  @override
  List<Object?> get props => [
    symbol,
    quantity,
    avgCost,
    ltp,
    invested,
    currentValue,
    pnl,
    pnlPercent,
  ];
}

/// Aggregate portfolio summary from the same price snapshot as rows.
class PortfolioSummary extends Equatable {
  const PortfolioSummary({
    required this.totalInvested,
    required this.currentValue,
    required this.totalPnl,
    required this.totalPnlPercent,
  });

  final Decimal totalInvested;
  final Decimal currentValue;
  final Decimal totalPnl;
  final Decimal totalPnlPercent;

  factory PortfolioSummary.empty() => PortfolioSummary(
    totalInvested: Decimal.zero,
    currentValue: Decimal.zero,
    totalPnl: Decimal.zero,
    totalPnlPercent: Decimal.zero,
  );

  @override
  List<Object?> get props => [
    totalInvested,
    currentValue,
    totalPnl,
    totalPnlPercent,
  ];
}

/// Pure P&L math shared by holdings UI and tests.
class PnlCalculator {
  const PnlCalculator();

  HoldingPnl row(Holding holding, Decimal ltp) {
    final invested = moneyTimesQty(holding.avgCost, holding.quantity);
    final currentValue = moneyTimesQty(ltp, holding.quantity);
    final pnl = roundHalfUp(currentValue - invested);
    final pnlPercent = invested == Decimal.zero
        ? Decimal.zero
        : roundHalfUp(
            (pnl / invested).toDecimal(scaleOnInfinitePrecision: 20) *
                Decimal.fromInt(100),
          );
    return HoldingPnl(
      symbol: holding.symbol,
      quantity: holding.quantity,
      avgCost: holding.avgCost,
      ltp: ltp,
      invested: invested,
      currentValue: currentValue,
      pnl: pnl,
      pnlPercent: pnlPercent,
    );
  }

  List<HoldingPnl> rows(
    List<Holding> holdings,
    Map<String, Decimal> ltps,
  ) {
    return holdings
        .map((h) => row(h, ltps[h.symbol] ?? h.avgCost))
        .toList(growable: false);
  }

  /// Aggregate from the same row snapshots so summary == sum(rows).
  PortfolioSummary summaryFromRows(List<HoldingPnl> rows) {
    if (rows.isEmpty) return PortfolioSummary.empty();
    var invested = Decimal.zero;
    var current = Decimal.zero;
    var pnl = Decimal.zero;
    for (final r in rows) {
      invested += r.invested;
      current += r.currentValue;
      pnl += r.pnl;
    }
    invested = roundHalfUp(invested);
    current = roundHalfUp(current);
    pnl = roundHalfUp(pnl);
    final pct = invested == Decimal.zero
        ? Decimal.zero
        : roundHalfUp(
            (pnl / invested).toDecimal(scaleOnInfinitePrecision: 20) *
                Decimal.fromInt(100),
          );
    return PortfolioSummary(
      totalInvested: invested,
      currentValue: current,
      totalPnl: pnl,
      totalPnlPercent: pct,
    );
  }
}
