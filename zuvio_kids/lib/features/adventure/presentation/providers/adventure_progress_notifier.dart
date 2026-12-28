import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';

/// Holds the stars won at each finished step, by step number.
/// Layer: Presentation
class AdventureProgressNotifier extends AsyncNotifier<Map<int, int>> {
  @override
  Future<Map<int, int>> build() async {
    final result = await ref.read(adventureRepositoryProvider).getStars();
    return result.getOrElse((_) => <int, int>{});
  }

  /// Saves [stars] for a step, unless the child already did better.
  Future<void> record(int stopNumber, int stars) async {
    final saved = await future;
    final updated = {
      ...saved,
      stopNumber: math.max(stars, saved[stopNumber] ?? 0),
    };
    state = AsyncData(updated);
    await ref.read(adventureRepositoryProvider).saveStars(updated);
  }

  /// Goes back to the first step (called on logout).
  Future<void> clear() async {
    // A first load that is still running would bring the old stars back
    await future;
    await ref.read(adventureRepositoryProvider).clear();
    state = const AsyncData(<int, int>{});
  }
}
