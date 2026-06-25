import 'package:flutter/material.dart';
import 'package:juegos_app/animation/confetti_animation.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/components/replay_popup.dart';
import 'package:juegos_app/components/word_tile.dart';
import 'package:juegos_app/main.dart';
import 'package:juegos_app/models/word.dart';
import 'package:provider/provider.dart';

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key});

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  List<Word> _gridWords = [];
  bool _isPreviewPhase = true;
  bool _dialogShown = false; // Track if dialog is already shown

  @override
  void initState() {
    super.initState();
    
    // Load saved progress first
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final gameManager = context.read<GameManager>();
      await gameManager.loadProgress();
      gameManager.addListener(_checkCompletion);
      
      // Setup the game after progress is loaded
      await _setUp();
      if (mounted) {
        _startPreview();
      }
    });
  }

  @override
  void dispose() {
    final gameManager = context.read<GameManager>();
    gameManager.removeListener(_checkCompletion);
    super.dispose();
  }

  void _checkCompletion() {
    final gameManager = context.read<GameManager>();

    // Check if we need to regenerate the grid (retry button clicked)
    if (gameManager.needsSetup) {
      gameManager.needsSetup = false;
      setState(() {
        _dialogShown = false;
      });
      _setUp().then((_) {
        if (mounted) {
          _startPreview();
        }
      });
      return;
    }

    if (_gridWords.isNotEmpty &&
        gameManager.answeredWords.length == _gridWords.length &&
        !gameManager.roundCompleted) {
      gameManager.checkLevelCompletion(_gridWords.length);
    }
  }

  void _startPreview() {
    if (!mounted) return;

    setState(() {
      _isPreviewPhase = true;
    });

    // Use level's preview duration (varies by difficulty)
    final gameManager = context.read<GameManager>();
    final previewSeconds = gameManager.currentLevel.previewDuration;

    Future.delayed(Duration(seconds: previewSeconds), () {
      if (mounted) {
        setState(() {
          _isPreviewPhase = false;
        });
        // Reset animation counters after preview phase
        gameManager.resetAnimationCounters();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final widthPadding = size.width * 0.10;
    final gameManager = context.watch<GameManager>();

    if (gameManager.roundCompleted && !_dialogShown) {
      _dialogShown = true; // Mark dialog as shown
      WidgetsBinding.instance.addPostFrameCallback((timestamp) {
        if (!mounted || !gameManager.roundCompleted) return;

        showDialog(
          barrierColor: Colors.black54,
          barrierDismissible: false,
          context: context,
          builder:
              (context) => ReplayPopup(
                gameManager: gameManager,
                onNextLevel: () {
                  if (!mounted) return;

                  Navigator.of(context).pop();
                  gameManager.nextLevel();

                  if (mounted) {
                    setState(() {
                      _gridWords.clear();
                      _dialogShown = false; // Reset flag
                    });
                    _setUp().then((_) {
                      if (mounted) {
                        _startPreview();
                      }
                    });
                  }
                },
              ),
        );
      });
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.fill,
              image: AssetImage('assets/images/background.jpg'),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              // Level title header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    '${gameManager.currentCategory} - ${gameManager.currentLevel.difficulty}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ),
              // Game grid
              Expanded(
                child: Center(
                  child:
                      _gridWords.isEmpty
                          ? CircularProgressIndicator()
                          : GridView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.only(
                              left: widthPadding,
                              right: widthPadding,
                            ),
                            itemCount:
                                _gridWords
                                    .length, // Use actual grid size, not theoretical
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: _calculateColumns(),
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: size.height * 0.28,
                                ),
                            itemBuilder:
                                (context, index) => WordTile(
                                  index: index,
                                  word: _gridWords[index],
                                  forceReveal: _isPreviewPhase,
                                ),
                          ),
                ),
              ),
            ],
          ),
        ),
        ConfettiAnimation(animate: gameManager.roundCompleted),
      ],
    );
  }

  Future<void> _setUp() async {
    final gameManager = context.read<GameManager>();

    // Load words for current category
    final categoryPath =
        categories[gameManager.currentCategoryIndex % categories.length];
    await populateSourceWords(categoryPath: categoryPath);

    final pairsNeeded = gameManager.currentLevel.pairsCount;

    // Ensure we don't try to use more pairs than available words
    final availablePairs = sourceWords.length;
    if (pairsNeeded > availablePairs) {
      print(
        'Warning: Not enough words (${availablePairs}) for ${pairsNeeded} pairs. Using ${availablePairs} pairs instead.',
      );
    }

    final actualPairs =
        pairsNeeded > availablePairs ? availablePairs : pairsNeeded;

    sourceWords.shuffle();

    if (mounted) {
      setState(() {
        _gridWords.clear();

        for (int i = 0; i < actualPairs; i++) {
          // Add first image card
          _gridWords.add(sourceWords[i]);
          // Add second identical image card
          _gridWords.add(
            Word(
              text: sourceWords[i].text,
              url: sourceWords[i].url,
            ),
          );
          print(
            'Added pair ${i + 1}: ${sourceWords[i].text} (image: ${sourceWords[i].url})',
          );
        }

        _gridWords.shuffle();
        print('Grid shuffled. Total cards: ${_gridWords.length}');
      });
    }
  }

  int _calculateColumns() {
    final gameManager = context.read<GameManager>();
    final idealColumns = gameManager.currentLevel.columns;
    final actualPairs = _gridWords.length ~/ 2;

    // If we have fewer pairs than ideal, adjust columns
    if (actualPairs < idealColumns) {
      return actualPairs;
    }
    return idealColumns;
  }
}
