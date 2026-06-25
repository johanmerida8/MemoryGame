import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _currentLevelKey = 'currentLevel';
  static const String _currentCategoryKey = 'currentCategory';
  static const String _masteryUnlockedKey = 'masteryUnlocked';

  static Future<void> saveProgress({
    required int levelIndex,
    required int categoryIndex,
    required bool masteryUnlocked,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentLevelKey, levelIndex);
    await prefs.setInt(_currentCategoryKey, categoryIndex);
    await prefs.setBool(_masteryUnlockedKey, masteryUnlocked);
  }

  static Future<Map<String, dynamic>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final levelIndex = prefs.getInt(_currentLevelKey) ?? 0;
    final categoryIndex = prefs.getInt(_currentCategoryKey) ?? 0;
    final masteryUnlocked = prefs.getBool(_masteryUnlockedKey) ?? false;

    return {
      'levelIndex': levelIndex,
      'categoryIndex': categoryIndex,
      'masteryUnlocked': masteryUnlocked,
    };
  }

  static Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}