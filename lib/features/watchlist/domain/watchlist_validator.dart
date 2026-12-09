import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';
import '../data/watchlist.dart';

/// Pure validation for watchlist names (no Flutter imports).
class WatchlistValidator {
  const WatchlistValidator();

  /// Returns a trimmed name or throws [ValidationFailure].
  String validateName(
    String raw, {
    required List<Watchlist> existing,
    String? excludeId,
  }) {
    final name = raw.trim();
    if (name.isEmpty) {
      throw const ValidationFailure('Name cannot be empty');
    }
    if (name.length > kWatchlistNameMaxLength) {
      throw ValidationFailure(
        'Name must be at most $kWatchlistNameMaxLength characters',
      );
    }
    final duplicate = existing.any(
      (w) =>
          w.id != excludeId && w.name.toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      throw const ValidationFailure('A watchlist with this name already exists');
    }
    return name;
  }
}
