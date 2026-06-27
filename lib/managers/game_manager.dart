import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:juegos_app/managers/audio_manager.dart';
import 'package:juegos_app/managers/tts_manager.dart';
import 'package:juegos_app/models/category_progress.dart';
import 'package:juegos_app/models/level.dart';
import 'package:juegos_app/models/word.dart';
import 'package:juegos_app/service/Progress_Service.dart';

class GameManager extends ChangeNotifier {
  Function(String)? onWordMatched;

  Map<int, Word> tappedWords = {};
  bool canFlip = false,
      reverseFlip = false,
      ignoreTaps = false,
      roundCompleted = false;
  bool needsSetup = false; // Flag to trigger grid regeneration
  List<int> answeredWords = [];

  bool isInitialized = false;

  // Per-category progress, keyed by categoryData index.
  Map<int, CategoryProgress> categoryProgress = {};

  int currentLevelIndex = 0;
  int currentCategoryIndex = 0;
  bool masteryUnlocked = false;
  bool everMastered = false; // permanent badge for the current category

  // Timer state — every level has a fixed, fair timer now (see models/level.dart).
  Timer? _countdownTimer;
  int remainingSeconds = 0;
  bool timeIsUp = false;
  bool isPaused = false;

  // Category data with both path and display name
  final List<Map<String, String>> categoryData = [
    {'path': 'assets/memory/animals/animals.json', 'name': 'Animals'},
    {'path': 'assets/memory/birds/birds.json', 'name': 'Birds'},
    {'path': 'assets/memory/farm_animals/farm_animals.json', 'name': 'Farm Animals'},
    {'path': 'assets/memory/wild_animals/wild_animals.json', 'name': 'Wild Animals'},
    {'path': 'assets/memory/sea_animals/sea_animals.json', 'name': 'Sea Animals'},
    {'path': 'assets/memory/insects/insects.json', 'name': 'Insects'},
    {'path': 'assets/memory/fruits/fruits.json', 'name': 'Fruits'},
    {'path': 'assets/memory/vegetables/vegetables.json', 'name': 'Vegetables'},
    {'path': 'assets/memory/food/food.json', 'name': 'Food'},
    {'path': 'assets/memory/drinks/drinks.json', 'name': 'Drinks'},
    {'path': 'assets/memory/colours/colours.json', 'name': 'Colours'},
    {'path': 'assets/memory/shapes/shapes.json', 'name': 'Shapes'},
    {'path': 'assets/memory/body_parts/body_parts.json', 'name': 'Body Parts'},
    {'path': 'assets/memory/clothes/clothes.json', 'name': 'Clothes'},
    {'path': 'assets/memory/classroom_objects/classroom_objects.json', 'name': 'Classroom Objects'},
    {'path': 'assets/memory/household_objects/household_objects.json', 'name': 'Household Objects'},
    {'path': 'assets/memory/kitchen_objects/kitchen_objects.json', 'name': 'Kitchen Objects'},
    {'path': 'assets/memory/transportation/transportation.json', 'name': 'Transportation'},
    {'path': 'assets/memory/weather/weather.json', 'name': 'Weather'},
    {'path': 'assets/memory/nature/nature.json', 'name': 'Nature'},
    {'path': 'assets/memory/space/space.json', 'name': 'Space'},
    {'path': 'assets/memory/musical_instruments/musical_instruments.json', 'name': 'Musical Instruments'},
    {'path': 'assets/memory/sports/sports.json', 'name': 'Sports'},
    {'path': 'assets/memory/professions/professions.json', 'name': 'Professions'},
  ];

  List<Level> get levels => buildLevels();
  Level get currentLevel => levels[currentLevelIndex];

  String get currentCategoryPath => categoryData[currentCategoryIndex]['path']!;
  String get currentCategoryName => categoryData[currentCategoryIndex]['name']!;
  String get currentCategory => categoryData[currentCategoryIndex]['name']!;

  bool get isLastLevel => currentLevelIndex == levels.length - 1;
  bool get isLastRequiredLevel => currentLevelIndex == levels.length - 2;
  bool get isMasteryLevel => currentLevelIndex == levels.length - 1;

  final TtsManager ttsManager = TtsManager();

  // Load saved progress (per-category only — no age group anymore).
  Future<void> loadProgress() async {
    if (isInitialized) return;

    await ttsManager.initialize();

    categoryProgress = await ProgressService.loadCategoryProgress();

    isInitialized = true;
    notifyListeners();
  }

  Future<void> _persistCurrentCategoryProgress() async {
    categoryProgress[currentCategoryIndex] = CategoryProgress(
      levelIndex: currentLevelIndex,
      masteryUnlocked: masteryUnlocked,
      everMastered: everMastered,
    );
    await ProgressService.saveCategoryProgress(categoryProgress);
  }

  /// Called from HomeScreen when a category card is tapped. Resumes saved
  /// progress for that category, or starts at Beginner if it's the first
  /// visit.
  void startCategory(int categoryIndex) {
    currentCategoryIndex = categoryIndex;
    final saved = categoryProgress[categoryIndex] ?? const CategoryProgress();

    // Resumes exactly where you left off, same as every other level —
    // including Mastery. Use the explicit "Start Over" button if you
    // want to deliberately reset a category back to Beginner.
    currentLevelIndex = saved.levelIndex;
    masteryUnlocked = saved.masteryUnlocked;
    everMastered = saved.everMastered;
    resetRound();
  }

  // ---------------- Timer ----------------

  void _handleTick(Timer timer) {
    if (remainingSeconds <= 1) {
      remainingSeconds = 0;
      timer.cancel();
      _onTimeUp();
    } else {
      remainingSeconds--;
    }
    notifyListeners();
  }

  /// Called on a fresh round (new level, retry) — resets the clock to the
  /// level's starting time and starts ticking.
  void _startTimerIfNeeded() {
    _countdownTimer?.cancel();
    timeIsUp = false;
    isPaused = false;

    if (!currentLevel.hasTimer) {
      remainingSeconds = 0;
      return;
    }

    remainingSeconds = currentLevel.startingSeconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), _handleTick);
  }

  /// Call when a match is confirmed, on timed levels only.
  void addTimeBonus() {
    if (!currentLevel.hasTimer || timeIsUp || isPaused) return;
    remainingSeconds += currentLevel.bonusPerMatch;
    notifyListeners();
  }

  void _onTimeUp() {
    timeIsUp = true;
    ignoreTaps = true;
    notifyListeners();
  }

  void stopTimer() {
    _countdownTimer?.cancel();
  }

  /// Freezes the countdown without losing the remaining time — used the
  /// moment the pause menu opens, so the clock never drains while the
  /// player is deciding what to do.
  void pauseTimer() {
    if (!currentLevel.hasTimer || timeIsUp || isPaused) return;
    _countdownTimer?.cancel();
    isPaused = true;
    notifyListeners();
  }

  /// Continues the countdown from wherever it was paused.
  void resumeTimer() {
    if (!isPaused) return;
    isPaused = false;
    if (currentLevel.hasTimer && !timeIsUp) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), _handleTick);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ---------------- Existing matching logic (unchanged) ----------------

  tileTapped({required int index, required Word word}) {
    if (tappedWords.length < 2) {
      tappedWords.addEntries([MapEntry(index, word)]);
      canFlip = true;

      if (tappedWords.length == 2) {
        ignoreTaps = true;
      }
    } else {
      canFlip = false;
    }

    notifyListeners();
  }

  int _animationCompletedCount = 0;
  int _reverseCompletedCount = 0;

  onAnimationCompleted({required bool isForward}) async {
    if (isForward) {
      _animationCompletedCount++;
    } else {
      _reverseCompletedCount++;
    }

    if (tappedWords.length == 2 && _animationCompletedCount == 2) {
      _animationCompletedCount = 0;

      if (tappedWords.entries.elementAt(0).value.text ==
          tappedWords.entries.elementAt(1).value.text) {
        answeredWords.addAll(tappedWords.keys);

        final matchedText = tappedWords.entries.elementAt(0).value.text;
        await ttsManager.speak(matchedText);

        onWordMatched?.call(matchedText);
        addTimeBonus();

        AudioManager.playAudio('Correct');

        tappedWords.clear();
        canFlip = false;
        ignoreTaps = false;
      } else {
        AudioManager.playAudio('Incorrect');
        reverseFlip = true;
      }

      Future.microtask(() => notifyListeners());
    } else if (!isForward && _reverseCompletedCount == 2) {
      _reverseCompletedCount = 0;
      reverseFlip = false;
      tappedWords.clear();
      ignoreTaps = false;
      _animationCompletedCount = 0;

      Future.microtask(() => notifyListeners());
    }
  }

  /// Advances to the next level within the current category. Does nothing
  /// once you're on Mastery — that's the end of the line for this category.
  Future<void> nextLevel() async {
    if (!isLastLevel) {
      currentLevelIndex++;
      resetRound();
      await _persistCurrentCategoryProgress();
    }
  }

  Future<void> unlockMastery() async {
    masteryUnlocked = true;
    await _persistCurrentCategoryProgress();
    notifyListeners();
  }

  Future<void> startMasteryLevel() async {
    currentLevelIndex = levels.length - 1;
    resetRound();
    await _persistCurrentCategoryProgress();
  }

  void resetAnimationCounters() {
    _animationCompletedCount = 0;
    _reverseCompletedCount = 0;
  }

  void resetRound() {
    tappedWords.clear();
    answeredWords.clear();
    canFlip = false;
    reverseFlip = false;
    ignoreTaps = false;
    roundCompleted = false;
    needsSetup = true;
    _animationCompletedCount = 0;
    _reverseCompletedCount = 0;
    _startTimerIfNeeded();
    notifyListeners();
  }

  void retryLevel() {
    resetRound();
  }

  /// Deliberately resets the current category all the way back to
  /// Beginner — clears the "Mastery unlocked" badge too, since the player
  /// explicitly asked to redo the whole category from scratch. Wired to
  /// the "Start Over" button in ReplayPopup.
  Future<void> restartCategory() async {
    currentLevelIndex = 0;
    masteryUnlocked = false;
    everMastered = false;
    resetRound();
    await _persistCurrentCategoryProgress();
  }

  void checkLevelCompletion(int totalCards) async {
    if (answeredWords.length == totalCards) {
      stopTimer();
      await AudioManager.playAudio('Round');

      await Future.delayed(const Duration(milliseconds: 1500));

      roundCompleted = true;
      if (isMasteryLevel) {
        everMastered = true; // earned once, kept forever for the home badge
      }
      await _persistCurrentCategoryProgress();
      Future.microtask(() => notifyListeners());
    }
  }
}