import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/stocks.dart';
import '../../../core/errors/failures.dart';
import '../../../core/theme/price_colors.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/money_format.dart';
import '../../../services/market_feed/quote_providers.dart';
import '../../../shared/models/enums.dart';
import '../../holdings/providers/holdings_providers.dart';
import '../../wallet/providers/wallet_providers.dart';
import '../providers/ticket_providers.dart';
import 'order_confirmation_screen.dart';

/// Full-screen simulated MARKET order ticket for one symbol.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  late final TextEditingController _qtyController;
  var _seeded = false;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    ref.read(ticketFormProvider(widget.symbol).notifier).state =
        TicketFormState(side: widget.initialSide, quantityText: '');
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(ticketFormProvider(widget.symbol));
    final quote = ref.watch(quoteProvider(widget.symbol));
    final wallet = ref.watch(walletBalanceProvider).valueOrNull ?? Decimal.zero;
    final holdings = ref.watch(holdingsProvider).valueOrNull ?? const [];
    final held =
        holdings
            .where((h) => h.symbol == widget.symbol)
            .map((h) => h.quantity)
            .firstOrNull ??
        0;
    final stock = stockBySymbol(widget.symbol);
    final ltp = quote?.ltp;
    final error = ticketValidationMessage(ref, widget.symbol);
    final busy = ref.watch(orderSubmitLockProvider);
    final canSubmit =
        error == null &&
        form.quantityText.trim().isNotEmpty &&
        !busy &&
        ltp != null;

    Decimal? projected;
    final qty = int.tryParse(form.quantityText);
    if (ltp != null && qty != null && qty > 0) {
      projected = moneyTimesQty(ltp, qty);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.symbol),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: Text(formatInr(wallet))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            stock?.companyName ?? widget.symbol,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            ltp == null ? '—' : formatLtp(ltp),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: quote?.lastDirection == PriceDirection.up
                  ? PriceColors.up
                  : quote?.lastDirection == PriceDirection.down
                  ? PriceColors.down
                  : null,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Live LTP · updates in real time',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          SegmentedButton<OrderSide>(
            segments: const [
              ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
              ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
            ],
            selected: {form.side},
            onSelectionChanged: (s) {
              ref.read(ticketFormProvider(widget.symbol).notifier).state = form
                  .copyWith(side: s.first);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity',
              errorText: error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (text) {
              final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
              if (digits != text) {
                _qtyController.value = TextEditingValue(
                  text: digits,
                  selection: TextSelection.collapsed(offset: digits.length),
                );
              }
              ref.read(ticketFormProvider(widget.symbol).notifier).state = form
                  .copyWith(quantityText: digits);
            },
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Order value',
            value: projected == null ? '—' : formatInr(projected),
          ),
          _InfoRow(label: 'Available balance', value: formatInr(wallet)),
          if (form.side == OrderSide.sell)
            _InfoRow(label: 'Shares held', value: '$held'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: canSubmit ? _submit : null,
            child: busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(form.side == OrderSide.buy ? 'Buy' : 'Sell'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    try {
      final result = await submitTicket(ref: ref, symbol: widget.symbol);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderConfirmationScreen(result: result),
        ),
      );
    } on AppFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      setState(() {});
    } on Object catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
