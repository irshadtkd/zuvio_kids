import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';

/// Reads and writes Adventure Path stars in SharedPreferences, as a list of
/// "step:stars" entries.
/// Layer: Data
class AdventureLocalDataSource {
  const AdventureLocalDataSource();

  Future<Map<int, int>> getStars() async {
    final prefs = await SharedPreferences.getInstance();
    final entries =
        prefs.getStringList(CommonKeys.prefAdventureStars) ?? <String>[];

    final starsByStop = <int, int>{};
    for (final entry in entries) {
      final parts = entry.split(':');
      final stop = int.tryParse(parts.first);
      final stars = int.tryParse(parts.last);
      if (parts.length == 2 && stop != null && stars != null) {
        starsByStop[stop] = stars;
      }
    }
    return starsByStop;
  }

  Future<void> saveStars(Map<int, int> starsByStop) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(CommonKeys.prefAdventureStars, [
      for (final MapEntry(key: stop, value: stars) in starsByStop.entries)
        '$stop:$stars',
    ]);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CommonKeys.prefAdventureStars);
  }
}
