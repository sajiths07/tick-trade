import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/market_feed/feed_config.dart';
import '../../../services/market_feed/quote_providers.dart';

/// Opens the feed tick-rate settings bottom sheet.
Future<void> showFeedSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => const FeedSettingsSheet(),
  );
}

/// Debug controls for tick rate presets and a live ticks/sec counter.
class FeedSettingsSheet extends ConsumerWidget {
  const FeedSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(tickRateProvider);
    final tps = ref.watch(measuredTicksPerSecProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Feed settings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Ticks/sec: ${tps.valueOrNull ?? 0}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in FeedTickPreset.values)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: rate == preset.ticksPerSecondPerStock,
                    onSelected: (_) {
                      ref.read(tickRateProvider.notifier).state =
                          preset.ticksPerSecondPerStock;
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
