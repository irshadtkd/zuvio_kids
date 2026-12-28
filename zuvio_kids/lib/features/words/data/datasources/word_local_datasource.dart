import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';

/// Reads and writes word topic stars in SharedPreferences, as a list of
/// "topic:stars" entries.
/// Layer: Data
class WordLocalDataSource {
  const WordLocalDataSource();

  Future<Map<WordTopic, int>> getStars() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = prefs.getStringList(CommonKeys.prefWordStars) ?? <String>[];
    final topics = WordTopic.values.asNameMap();

    final starsByTopic = <WordTopic, int>{};
    for (final entry in entries) {
      final parts = entry.split(':');
      final topic = topics[parts.first];
      final stars = int.tryParse(parts.last);
      if (topic != null && stars != null) starsByTopic[topic] = stars;
    }
    return starsByTopic;
  }

  Future<void> saveStars(Map<WordTopic, int> starsByTopic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(CommonKeys.prefWordStars, [
      for (final MapEntry(key: topic, value: stars) in starsByTopic.entries)
        '${topic.name}:$stars',
    ]);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CommonKeys.prefWordStars);
  }
}
