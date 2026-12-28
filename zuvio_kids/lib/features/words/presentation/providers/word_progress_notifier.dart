import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';

/// Holds the stars won in each finished topic.
/// Layer: Presentation
class WordProgressNotifier extends AsyncNotifier<Map<WordTopic, int>> {
  @override
  Future<Map<WordTopic, int>> build() async {
    final result = await ref.read(wordRepositoryProvider).getStars();
    return result.getOrElse((_) => <WordTopic, int>{});
  }

  /// Saves [stars] for a topic, unless the child already did better.
  Future<void> record(WordTopic topic, int stars) async {
    final saved = await future;
    final updated = {...saved, topic: math.max(stars, saved[topic] ?? 0)};
    state = AsyncData(updated);
    await ref.read(wordRepositoryProvider).saveStars(updated);
  }

  /// Forgets all stars (called on logout).
  Future<void> clear() async {
    // A first load that is still running would bring the old stars back
    await future;
    await ref.read(wordRepositoryProvider).clear();
    state = const AsyncData(<WordTopic, int>{});
  }
}
