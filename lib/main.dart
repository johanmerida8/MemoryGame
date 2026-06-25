// import 'package:cloudinary_flutter/cloudinary_context.dart';
// import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:juegos_app/Theme/theme_data.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/models/word.dart';
import 'package:juegos_app/screens/error_screen.dart';
import 'package:juegos_app/screens/loading_screen.dart';
import 'package:juegos_app/screens/memory_game.dart';

import 'package:provider/provider.dart';

List<Word> sourceWords = [];

// List of available categories
final List<String> categories = [
  'assets/memory/colours/colours.json',
  'assets/memory/animals/animals.json',
  'assets/memory/sea_animals/sea-animals.json',
  'assets/memory/wild_animals/wild-animals.json',
  'assets/memory/fruits/fruits.json',
  'assets/memory/vegetables/vegetables.json',
  'assets/memory/clothes/clothes.json',
  'assets/memory/body_parts/body-parts.json',
  'assets/memory/classroom_objects/classroom-objects.json',
];

int currentCategoryIndex = 0;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ignore: deprecated_member_use
  // CloudinaryContext.cloudinary = Cloudinary.fromCloudName(
  //   cloudName: "dsgovrpgp"
  // );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(
    FutureBuilder(
      future: populateSourceWords(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('Error loading images: ${snapshot.error}');
          return MaterialApp(
            home: Material(
              child: ErrorScreen(),
            ),
          );
        }
        if (snapshot.hasData) {
          if (sourceWords.isEmpty) {
            return MaterialApp(
              home: Material(
                child: ErrorScreen(),
              ),
            );
          }
          return const MyApp();
        } else {
          return MaterialApp(
            home: LoadingScreen(),
          );
        }
      },
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Games',
      theme: appTheme,
      home: Material(
        child: ChangeNotifierProvider(
          create: (_) => GameManager(),
          child: MemoryGame(),
        ),
      ),
    );
  }
}

Future<int> populateSourceWords({String? categoryPath}) async {
  try {
    print('Loading images from local assets...');
    
    // Use provided category or get current from list
    final String jsonPath = categoryPath ?? categories[currentCategoryIndex % categories.length];
    
    // Load JSON file from assets
    final String jsonString = await rootBundle.loadString(jsonPath);
    final List<dynamic> jsonData = json.decode(jsonString);

    sourceWords.clear(); // Clear existing words

    for (var item in jsonData) {
      sourceWords.add(Word(
        text: item['text'],
        url: item['url'],
      ));
    }

    print('Successfully loaded ${sourceWords.length} images from $jsonPath');
    return sourceWords.length;
  } catch (e) {
    print('Error loading images from assets: $e');
    print('Loading fallback data instead...');
    return _loadFallbackData();
  }
}

// Function to load next category
Future<void> loadNextCategory() async {
  currentCategoryIndex++;
  await populateSourceWords();
}
int _loadFallbackData() {
  sourceWords.clear();
  
  // Add fallback words that don't require internet
  sourceWords.addAll([
    Word(text: 'apple', url: ''),
    Word(text: 'banana', url: ''),
    Word(text: 'orange', url: ''),
    Word(text: 'grape', url: ''),
    Word(text: 'cherry', url: ''),
    Word(text: 'lemon', url: ''),
  ]);
  
  print('Loaded ${sourceWords.length} fallback words');
  return sourceWords.length;
}
