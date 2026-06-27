// import 'package:cloudinary_flutter/cloudinary_context.dart';
// import 'package:cloudinary_url_gen/cloudinary.dart';
// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:juegos_app/Theme/theme_data.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/models/word.dart';
// import 'package:juegos_app/screens/home_screen.dart';
import 'package:juegos_app/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

List<Word> sourceWords = [];

// Global reference to GameManager
GameManager? _gameManager;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // No global orientation lock here — HomeScreen sets portrait, GameScreen
  // sets landscape. See screens/game_screen.dart.

  // Initialize GameManager and load data
  final gameManager = GameManager();
  _gameManager = gameManager;

  // Load saved per-category progress first
  await gameManager.loadProgress();

  // Load initial category using GameManager's current category path
  await populateSourceWords(categoryPath: gameManager.currentCategoryPath);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider wraps MaterialApp (not just `home`) so GameManager survives
    // navigation between HomeScreen and GameScreen.
    return ChangeNotifierProvider.value(
      value: _gameManager!,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Games',
        theme: appTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

Future<int> populateSourceWords({String? categoryPath}) async {
  try {
    String jsonPath = categoryPath ?? _gameManager?.currentCategoryPath ?? '';

    if (jsonPath.isEmpty) {
      print('No category path available');
      return _loadFallbackData();
    }

    final String jsonString = await rootBundle.loadString(jsonPath);

    final List<dynamic> jsonData = json.decode(jsonString);

    sourceWords.clear();

    for (var i = 0; i < jsonData.length; i++) {
      var item = jsonData[i];
      final text = item['text'] ?? 'Unknown';
      final url = item['url'] ?? '';
      sourceWords.add(Word(text: text, url: url));
    }

    return sourceWords.length;
  } catch (e) {
    print('Error loading images from assets: $e');
    print('Loading fallback data instead...');
    return _loadFallbackData();
  }
}

Future<void> reloadCurrentCategory() async {
  if (_gameManager == null) return;
  await populateSourceWords(categoryPath: _gameManager!.currentCategoryPath);
}

int _loadFallbackData() {
  sourceWords.clear();

  sourceWords.addAll([
    Word(text: 'apple', url: ''),
    Word(text: 'banana', url: ''),
    Word(text: 'orange', url: ''),
    Word(text: 'grape', url: ''),
    Word(text: 'cherry', url: ''),
    Word(text: 'lemon', url: ''),
  ]);

  return sourceWords.length;
}