import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failures.dart';
import '../data/watchlist.dart';
import '../providers/watchlist_providers.dart';

Future<void> showCreateWatchlistDialog(BuildContext context, WidgetRef ref) {
  final container = ProviderScope.containerOf(context);
  return _showNameDialog(
    context: context,
    title: 'Create watchlist',
    onSubmit: (name) async {
      final list = await container.read(watchlistsProvider.notifier).create(name);
      container.read(selectedWatchlistIdProvider.notifier).state = list.id;
    },
  );
}

Future<void> showRenameWatchlistDialog(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) {
  final container = ProviderScope.containerOf(context);
  return _showNameDialog(
    context: context,
    title: 'Rename watchlist',
    initial: watchlist.name,
    onSubmit: (name) => container
        .read(watchlistsProvider.notifier)
        .rename(watchlist.id, name),
  );
}

/// Confirm before removing a single stock from a watchlist.
Future<bool> confirmRemoveStock(
  BuildContext context, {
  required String symbol,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Remove stock?'),
      content: Text('Remove $symbol from this watchlist?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<void> showManageWatchlistSheet(
  BuildContext context,
  WidgetRef ref,
  Watchlist watchlist,
) {
  final container = ProviderScope.containerOf(context);
  final rootContext = context;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(sheetContext);
                showRenameWatchlistDialog(rootContext, ref, watchlist);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(sheetContext).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(
                  color: Theme.of(sheetContext).colorScheme.error,
                ),
              ),
              onTap: () async {
                Navigator.pop(sheetContext);
                final confirmed = await showDialog<bool>(
                  context: rootContext,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete watchlist?'),
                    content: Text(
                      'Delete "${watchlist.name}"? This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                try {
                  await container
                      .read(watchlistsProvider.notifier)
                      .delete(watchlist.id);
                  container.read(selectedWatchlistIdProvider.notifier).state =
                      null;
                } on AppFailure catch (e) {
                  if (rootContext.mounted) {
                    ScaffoldMessenger.of(rootContext).showSnackBar(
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
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => _WatchlistNameDialog(
      title: title,
      initial: initial,
      onSubmit: onSubmit,
    ),
  );
}

/// Owns the [TextEditingController] for the full dialog lifetime.
class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.onSubmit,
    this.initial = '',
  });

  final String title;
  final String initial;
  final Future<void> Function(String name) onSubmit;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_controller.text);
      if (mounted) Navigator.pop(context);
    } on AppFailure catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _saving = false;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: 'Name',
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
