import 'package:flutter/material.dart';
import 'package:juegos_app/managers/game_manager.dart';
// import 'package:provider/provider.dart';

class ReplayPopup extends StatelessWidget {
  const ReplayPopup({super.key, required this.onNextLevel, required this.gameManager});
  
  final VoidCallback onNextLevel;
  final GameManager gameManager;

  @override
  Widget build(BuildContext context) {
    // final gameManager = context.read<GameManager>();
    final bool isLastRequiredLevel = gameManager.isLastRequiredLevel && !gameManager.isMasteryLevel;
    final bool hasNextCategory = !gameManager.isLastCategory;
    final bool hasNextLevel = !gameManager.isLastLevel && gameManager.masteryUnlocked;
    final bool canProgressNormally = (!gameManager.isLastLevel && !isLastRequiredLevel) || hasNextCategory;
    final bool showMasteryOption = isLastRequiredLevel && !gameManager.masteryUnlocked;
    final bool isGameComplete = gameManager.isLastCategory && (gameManager.isLastLevel || (isLastRequiredLevel && !gameManager.masteryUnlocked));
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.purple.shade300, Colors.blue.shade300],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.celebration, size: 60, color: Colors.amber),
              SizedBox(height: 12),
              Text(
                'Level Complete!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '${gameManager.currentCategory} - ${gameManager.currentLevel.difficulty}',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
              SizedBox(height: 16),
              // Retry current level button (always visible)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  gameManager.resetRound();
                },
                icon: Icon(Icons.replay),
                label: Text('Retry Level'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 10),
              if (canProgressNormally || hasNextLevel) ...[
                ElevatedButton.icon(
                  onPressed: onNextLevel,
                  icon: Icon(Icons.arrow_forward),
                  label: Text(hasNextCategory && (isLastRequiredLevel || gameManager.isLastLevel) ? 'Next Category' : 'Next Level'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              SizedBox(height: 10),
              if (showMasteryOption) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    gameManager.unlockMastery();
                    Navigator.of(context).pop();
                    gameManager.startMasteryLevel();
                  },
                  icon: Icon(Icons.emoji_events),
                  label: Text('Try Mastery Level'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 10),
              ],
              if (isGameComplete) ...[
                Text(
                  'Congratulations! You completed all levels!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    gameManager.resetGame();
                  },
                  icon: Icon(Icons.restart_alt),
                  label: Text('Start Over'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}