import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:juegos_app/models/category_progress.dart';

// NOTE: this replaces the old single-pointer progress format
// (currentLevel/currentCategory/masteryUnlocked as one global value) with
// per-category progress, since the home screen needs to show independent
// progress for every category. Old saved progress from before this change
// won't be found under the new key, so everyone effectively starts fresh
// once — acceptable for an app still in development.
class ProgressService {
  static const String _categoryProgressKey = 'categoryProgress';

  static Future<void> saveCategoryProgress(Map<int, CategoryProgress> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> encoded = progress.map(
      (key, value) => MapEntry(key.toString(), value.toJson()),
    );
    await prefs.setString(_categoryProgressKey, json.encode(encoded));
  }

  static Future<Map<int, CategoryProgress>> loadCategoryProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_categoryProgressKey);
    if (raw == null) return {};

    final Map<String, dynamic> decoded = json.decode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(int.parse(key), CategoryProgress.fromJson(value as Map<String, dynamic>)),
    );
  }

  static Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_categoryProgressKey);
  }
}