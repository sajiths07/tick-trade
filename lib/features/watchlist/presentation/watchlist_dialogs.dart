import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failures.dart';
import '../data/watchlist.dart';
import '../providers/watchlist_providers.dart';

Future<void> showCreateWatchlistDialog(BuildContext context, WidgetRef ref) {
  return _showNameDialog(
    context: context,
    title: 'Create watchlist',
    onSubmit: (name) async {
      final list = await ref.read(watchlistsProvider.notifier).create(name);
      ref.read(selectedWatchlistIdProvider.notifier).state = list.id;
    },
  );
}

Future<void> showRenameWatchlistDialog(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) {
  return _showNameDialog(
    context: context,
    title: 'Rename watchlist',
    initial: watchlist.name,
    onSubmit: (name) =>
        ref.read(watchlistsProvider.notifier).rename(watchlist.id, name),
  );
}

Future<void> showManageWatchlistSheet(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(context);
                showRenameWatchlistDialog(context, ref, watchlist);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete watchlist?'),
                    content: Text('Delete "${watchlist.name}"? This cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                try {
                  await ref
                      .read(watchlistsProvider.notifier)
                      .delete(watchlist.id);
                  ref.read(selectedWatchlistIdProvider.notifier).state = null;
                } on AppFailure catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.message)),
                    );
                  }
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showNameDialog({
  required BuildContext context,
  required String title,
  required Future<void> Function(String name) onSubmit,
  String initial = '',
}) async {
  final controller = TextEditingController(text: initial);
  String? error;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Name',
                errorText: error,
              ),
              onSubmitted: (_) async {
                try {
                  await onSubmit(controller.text);
                  if (context.mounted) Navigator.pop(context);
                } on AppFailure catch (e) {
                  setState(() => error = e.message);
                }
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  try {
                    await onSubmit(controller.text);
                    if (context.mounted) Navigator.pop(context);
                  } on AppFailure catch (e) {
                    setState(() => error = e.message);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
  controller.dispose();
}
