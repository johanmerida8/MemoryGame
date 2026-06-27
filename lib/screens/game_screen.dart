import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:juegos_app/screens/memory_game.dart';

/// Thin wrapper responsible only for orientation: forces landscape while
/// the game is on screen, and restores portrait when leaving (back button,
/// "Back to categories", etc.) so the home screen always renders correctly.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: MemoryGame(),
    );
  }
}