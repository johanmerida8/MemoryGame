import 'package:flutter/widgets.dart';
import 'package:juegos_app/managers/audio_manager.dart';
import 'package:juegos_app/managers/tts_manager.dart';
import 'package:juegos_app/models/word.dart';
import 'package:juegos_app/models/level.dart';
import 'package:juegos_app/service/Progress_Service.dart';

class GameManager extends ChangeNotifier {
  Map<int, Word> tappedWords = {};
  bool canFlip = false,
      reverseFlip = false,
      ignoreTaps = false,
      roundCompleted = false;
  bool needsSetup = false; // Flag to trigger grid regeneration
  List<int> answeredWords = [];

  // Level progression
  int currentLevelIndex = 0;
  int currentCategoryIndex = 0;
  bool masteryUnlocked = false; // Track if mastery level is unlocked
  bool isInitialized = false; // Track if progress has been loaded

  final List<Level> levels = [
    Level(
      columns: 3,
      rows: 2,
      difficulty: 'Beginner',
      flipAnimationDuration: 1200, // Slower for beginners
      previewDuration: 5, // 5 seconds to memorize 3 pairs
    ),
    Level(
      columns: 4,
      rows: 2,
      difficulty: 'Intermediate',
      flipAnimationDuration: 1000, // Slightly faster
      previewDuration: 5, // 5 seconds to memorize 4 pairs
    ),
    Level(
      columns: 5,
      rows: 2,
      difficulty: 'Advanced',
      flipAnimationDuration: 900, // Faster
      previewDuration: 6, // 6 seconds for 5 pairs
    ),
    Level(
      columns: 6,
      rows: 2,
      difficulty: 'Mastery',
      flipAnimationDuration: 800, // Fastest
      previewDuration: 7, // 7 seconds for 6 pairs - challenging but fair
    ),
  ];

  final List<String> categories = [
    'Colours',
    'Animals',
    'Sea Animals',
    'Wild Animals',
    'Fruits',
    'Vegetables',
    'Clothes',
    'Body Parts',
    'Classroom Objects',
  ];

  Level get currentLevel => levels[currentLevelIndex];
  String get currentCategory => categories[currentCategoryIndex];
  bool get isLastLevel => currentLevelIndex == levels.length - 1;
  bool get isLastCategory => currentCategoryIndex == categories.length - 1;
  bool get isLastRequiredLevel =>
      currentLevelIndex == levels.length - 2; // Advanced is last required
  bool get isMasteryLevel => currentLevelIndex == levels.length - 1;
 
  final TtsManager ttsManager = TtsManager();

  // Load saved progress
  Future<void> loadProgress() async {
    if (isInitialized) return; // Prevent loading multiple times

    // initialize TTS
    await ttsManager.initialize();
    
    final progress = await ProgressService.loadProgress();
    currentLevelIndex = progress['levelIndex'] as int;
    currentCategoryIndex = progress['categoryIndex'] as int;
    masteryUnlocked = progress['masteryUnlocked'] as bool;
    isInitialized = true;
    
    print('Progress loaded: Level $currentLevelIndex, Category $currentCategoryIndex, Mastery: $masteryUnlocked');
    notifyListeners();
  }

  // Save current progress
  Future<void> saveProgress() async {
    await ProgressService.saveProgress(
      levelIndex: currentLevelIndex,
      categoryIndex: currentCategoryIndex,
      masteryUnlocked: masteryUnlocked,
    );
    print('Progress saved: Level $currentLevelIndex, Category $currentCategoryIndex');
  }

  tileTapped({required int index, required Word word}) {
    if (tappedWords.length < 2) {
      tappedWords.addEntries([MapEntry(index, word)]);
      print(
        'Tapped card at index $index: text="${word.text}", url="${word.url}"',
      );
      canFlip = true;

      // Only ignore taps after we have 2 cards
      if (tappedWords.length == 2) {
        ignoreTaps = true;
        print('Two cards tapped - comparing:');
        print('  Card 1: "${tappedWords.entries.elementAt(0).value.text}"');
        print('  Card 2: "${tappedWords.entries.elementAt(1).value.text}"');
      }
    } else {
      canFlip = false;
    }

    notifyListeners();
  }

  int _animationCompletedCount = 0;
  int _reverseCompletedCount = 0;

  onAnimationCompleted({required bool isForward}) async {
    // Track how many cards have completed their animation
    if (isForward) {
      _animationCompletedCount++;
      print(
        'Forward count: $_animationCompletedCount, tapped: ${tappedWords.length}',
      );
    } else {
      _reverseCompletedCount++;
      print('Reverse count: $_reverseCompletedCount');
    }

    // Only process when both cards have finished flipping forward
    if (tappedWords.length == 2 && _animationCompletedCount == 2) {
      _animationCompletedCount = 0; // Reset counter

      if (tappedWords.entries.elementAt(0).value.text ==
          tappedWords.entries.elementAt(1).value.text) {
        // Match found!
        answeredWords.addAll(tappedWords.keys);

        // speak the matched word text from JSON
        final matchedText = tappedWords.entries.elementAt(0).value.text;
        await ttsManager.speak(matchedText); // speaks the word

        AudioManager.playAudio(
          'Correct',
        ); // Play without await to avoid blocking

        tappedWords.clear();
        canFlip = false; // Reset canFlip after match
        ignoreTaps = false;
      } else {
        // No match
        AudioManager.playAudio(
          'Incorrect',
        ); // Play without await to avoid blocking
        reverseFlip = true;
      }

      // Defer notifyListeners to avoid calling it during build phase
      Future.microtask(() => notifyListeners());
    } else if (!isForward && _reverseCompletedCount == 2) {
      // Handle reverse animation (flipping back when no match) - wait for both cards
      _reverseCompletedCount = 0; // Reset counter
      reverseFlip = false;
      tappedWords.clear();
      ignoreTaps = false;
      _animationCompletedCount = 0; // Reset forward counter too

      // Defer notifyListeners to avoid calling it during build phase
      Future.microtask(() => notifyListeners());
    }
  }

  Future<void> nextLevel() async {
    // Skip mastery level if not unlocked
    if (!isLastLevel &&
        !(currentLevelIndex == levels.length - 2 && !masteryUnlocked)) {
      currentLevelIndex++;
      resetRound();
      await saveProgress();
    } else if (!isLastCategory && (isLastLevel || isLastRequiredLevel)) {
      // Move to next category and reset to first level
      currentCategoryIndex++;
      currentLevelIndex = 0;
      // Reset mastery unlock for new category
      masteryUnlocked = false;
      resetRound();
      await saveProgress();
    } else if (isLastRequiredLevel && !masteryUnlocked) {
      // Completed Advanced, move to next category
      if (!isLastCategory) {
        currentCategoryIndex++;
        currentLevelIndex = 0;
        masteryUnlocked = false;
        resetRound();
        await saveProgress();
      }
    }
  }

  Future<void> unlockMastery() async {
    masteryUnlocked = true;
    await saveProgress();
    notifyListeners();
  }

  void startMasteryLevel() {
    currentLevelIndex = levels.length - 1;
    resetRound();
  }

  void resetAnimationCounters() {
    _animationCompletedCount = 0;
    _reverseCompletedCount = 0;
    print('Animation counters reset');
  }

  void resetRound() {
    tappedWords.clear();
    answeredWords.clear();
    canFlip = false;
    reverseFlip = false;
    ignoreTaps = false;
    roundCompleted = false;
    needsSetup = true; // Signal that grid needs to be regenerated
    _animationCompletedCount = 0;
    _reverseCompletedCount = 0;
    notifyListeners();
  }

  Future<void> resetGame() async {
    currentLevelIndex = 0;
    currentCategoryIndex = 0;
    masteryUnlocked = false;
    resetRound();
    await saveProgress();
  }

  void checkLevelCompletion(int totalCards) async {
    // Check if all pairs are matched based on actual card count
    if (answeredWords.length == totalCards) {
      await AudioManager.playAudio('Round');
      print('Level completed!');
      roundCompleted = true;
      Future.microtask(() => notifyListeners());
    }
  }
}
