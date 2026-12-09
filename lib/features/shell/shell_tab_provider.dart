import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom-nav index shared so confirmation can jump to Holdings.
final shellTabIndexProvider = StateProvider<int>((ref) => 0);
