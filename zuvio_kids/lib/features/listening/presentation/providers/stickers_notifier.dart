import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';

/// Holds the animal ids of the stickers won so far.
/// Layer: Presentation
class StickersNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    final result = await ref.read(stickerRepositoryProvider).getStickers();
    return result.getOrElse((_) => <String>[]);
  }

  /// Gives the next sticker the child does not have yet and returns its animal
  /// id, or null if the album is full.
  Future<String?> awardNext() async {
    final owned = await future;
    final missing =
        ListeningQuestionData.animalIds.where((id) => !owned.contains(id));
    if (missing.isEmpty) return null;

    final sticker = missing.first;
    final updated = [...owned, sticker];
    state = AsyncData(updated);
    await ref.read(stickerRepositoryProvider).saveStickers(updated);
    return sticker;
  }

  /// Empties the album (called on logout).
  Future<void> clear() async {
    // A first load that is still running would bring the old stickers back
    await future;
    await ref.read(stickerRepositoryProvider).clear();
    state = const AsyncData(<String>[]);
  }
}
