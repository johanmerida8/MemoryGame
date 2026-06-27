import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:juegos_app/components/category_card.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/screens/game_screen.dart';
import 'package:provider/provider.dart';

const List<String> difficultyNames = ['Beginner', 'Intermediate', 'Advanced', 'Mastery'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  String _progressLabelFor(GameManager gameManager, int categoryIndex) {
    final progress = gameManager.categoryProgress[categoryIndex];
    if (progress == null) return 'Not started';

    if (progress.everMastered) return 'Mastery unlocked';
    return difficultyNames[progress.levelIndex];
  }

  @override
  Widget build(BuildContext context) {
    final gameManager = context.watch<GameManager>();

    return Scaffold(
      backgroundColor: const Color(0xFFEFEFF7),
      appBar: AppBar(
        title: const Text('Choose a category'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: gameManager.categoryData.length,
          itemBuilder: (context, index) {
            final category = gameManager.categoryData[index];
            return CategoryCard(
              categoryName: category['name']!,
              jsonPath: category['path']!,
              progressLabel: _progressLabelFor(gameManager, index),
              onTap: () {
                gameManager.startCategory(index);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}