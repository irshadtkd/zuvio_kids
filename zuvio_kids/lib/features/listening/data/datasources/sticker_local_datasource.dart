import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';

/// Reads and writes won stickers in SharedPreferences.
/// Layer: Data
class StickerLocalDataSource {
  const StickerLocalDataSource();

  Future<List<String>> getStickers() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(CommonKeys.prefStickers) ?? <String>[];
  }

  Future<void> saveStickers(List<String> animalIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(CommonKeys.prefStickers, animalIds);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CommonKeys.prefStickers);
  }
}
