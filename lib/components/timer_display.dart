import 'package:flutter/material.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:provider/provider.dart';

/// Solid white pill countdown, matching the existing title pill style.
/// Returns nothing on levels without a timer (Beginner).
class TimerDisplay extends StatelessWidget {
  const TimerDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final gameManager = context.watch<GameManager>();

    if (!gameManager.currentLevel.hasTimer) {
      return const SizedBox.shrink();
    }

    final seconds = gameManager.remainingSeconds;
    final isWarning = seconds <= 10;
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    final label = '$minutes:${secs.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: isWarning ? Colors.redAccent : Colors.deepPurple,
        ),
      ),
    );
  }
}