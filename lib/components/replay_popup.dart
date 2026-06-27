import 'package:flutter/material.dart';
import 'package:juegos_app/managers/game_manager.dart';

class ReplayPopup extends StatelessWidget {
  const ReplayPopup({super.key, required this.onNextLevel, required this.gameManager});

  final VoidCallback onNextLevel;
  final GameManager gameManager;

  @override
  Widget build(BuildContext context) {
    final bool isMastery = gameManager.isMasteryLevel;
    final bool justFinishedAdvanced = gameManager.isLastRequiredLevel;
    final bool showMasteryOption = justFinishedAdvanced && !gameManager.masteryUnlocked;
    final bool showNextLevel = !isMastery && !showMasteryOption;

    // Name the destination level explicitly (e.g. "Go to Mastery") rather
    // than a generic "Next Level" label.
    final String? nextLevelName =
        showNextLevel ? gameManager.levels[gameManager.currentLevelIndex + 1].difficulty : null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.75,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.purple.shade300, Colors.blue.shade300],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.celebration, size: 30, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'Level Complete!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              '${gameManager.currentCategoryName} - ${gameManager.currentLevel.difficulty}',
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            SizedBox(height: 12),

            // Retry — "Repeat" at Mastery, "Retry Level" everywhere else.
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                gameManager.resetRound();
              },
              icon: Icon(Icons.replay, size: 18),
              label: Text(isMastery ? 'Repeat' : 'Retry Level', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                minimumSize: Size(160, 32),
                textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),

            // Next Level — names the destination level directly.
            if (showNextLevel) ...[
              SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: onNextLevel,
                icon: Icon(Icons.arrow_forward, size: 18),
                label: Text('Go to $nextLevelName', style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  minimumSize: Size(160, 32),
                  textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],

            // Try Mastery — only the first time finishing Advanced.
            if (showMasteryOption) ...[
              SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: () {
                  gameManager.unlockMastery();
                  Navigator.of(context).pop();
                  gameManager.startMasteryLevel();
                },
                icon: Icon(Icons.emoji_events, size: 18),
                label: Text('Try Mastery Level', style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  minimumSize: Size(160, 32),
                  textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],

            if (isMastery) ...[
              SizedBox(height: 6),
              Text(
                "You've mastered this category! Repeat it anytime, or start over.",
                style: TextStyle(fontSize: 12, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6),

              // Start Over — the player's deliberate choice, not the
              // system's. Resets the whole category to Beginner and
              // clears the "Mastery unlocked" badge on the home screen.
              ElevatedButton.icon(
                onPressed: () {
                  gameManager.restartCategory();
                  Navigator.of(context).pop(); // close dialog
                  Navigator.of(context).pop(); // back to home
                },
                icon: Icon(Icons.restart_alt, size: 18),
                label: Text('Start Over', style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  minimumSize: Size(160, 32),
                  textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],

            // Back to categories — always available, at every level. Green
            // for an actual full completion (Mastery), grey as a plain
            // neutral exit everywhere else.
            SizedBox(height: 6),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
                Navigator.of(context).pop(); // back to home
              },
              icon: Icon(Icons.home, size: 18),
              label: Text('Back to categories', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: isMastery ? Colors.green : Colors.grey.shade700,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                minimumSize: Size(160, 32),
                textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}