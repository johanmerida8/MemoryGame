import 'package:flutter/material.dart';
import 'package:juegos_app/animation/confetti_animation.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/components/leave_game_popup.dart';
import 'package:juegos_app/components/replay_popup.dart';
import 'package:juegos_app/components/time_up_popup.dart';
import 'package:juegos_app/components/timer_display.dart';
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
  bool _dialogShown = false;
  bool _timeUpDialogShown = false;

  // Cached so dispose() never has to call context.read on a
  // possibly-deactivated context.
  late GameManager _gameManager;

  // Floating text variables
  String? _matchedWord;
  bool _showMatchedWord = false;

  Key _gridKey = UniqueKey();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final gameManager = context.read<GameManager>();
      _gameManager = gameManager;

      // Connect the callback for floating text
      gameManager.onWordMatched = (word) {
        displayMatchedWord(word);
      };

      await gameManager.loadProgress();
      gameManager.addListener(_checkCompletion);
      await _setUp();
      if (mounted) {
        _startPreview();
      }
    });
  }

  @override
  void dispose() {
    _gameManager.removeListener(_checkCompletion);
    super.dispose();
  }

  void _checkCompletion() {
    final gameManager = context.read<GameManager>();

    if (gameManager.needsSetup) {
      gameManager.needsSetup = false;
      setState(() {
        _dialogShown = false;
        _timeUpDialogShown = false;
        _gridWords.clear();
        _showMatchedWord = false;
        _matchedWord = null;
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

    final gameManager = context.read<GameManager>();
    final previewSeconds = gameManager.currentLevel.previewDuration;

    Future.delayed(Duration(seconds: previewSeconds), () {
      if (mounted) {
        setState(() {
          _isPreviewPhase = false;
        });
        gameManager.resetAnimationCounters();
      }
    });
  }

  // Display matched word as floating text
  void displayMatchedWord(String word) {
    setState(() {
      _matchedWord = word;
      _showMatchedWord = true;
    });

    // Hide after 1.5 seconds
    Future.delayed(Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _showMatchedWord = false;
        });

        // Check if level is complete after floating text disappears
        final gameManager = context.read<GameManager>();
        if (gameManager.roundCompleted && !_dialogShown) {
          _dialogShown = true;
          // The build method will handle showing the dialog
        }
      }
    });
  }

  void _restartAfterTimeUp(GameManager gameManager) {
    gameManager.retryLevel();

    setState(() {
      _gridWords.clear();
      _dialogShown = false;
      _timeUpDialogShown = false;
      _showMatchedWord = false;
      _matchedWord = null;
      _isPreviewPhase = true;
      _gridKey = UniqueKey();
    });

    _setUp().then((_) {
      if (mounted) {
        _startPreview();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final widthPadding = size.width * 0.10;
    final gameManager = context.watch<GameManager>();

    // Show "Time's up" popup only when the timer hit zero, the level
    // popup isn't already showing, and we haven't shown it yet this round.
    if (gameManager.timeIsUp && !gameManager.roundCompleted && !_timeUpDialogShown) {
      _timeUpDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((timestamp) {
        if (!mounted || !gameManager.timeIsUp) return;

        showDialog(
          barrierColor: Colors.black54,
          barrierDismissible: false,
          context: context,
          builder: (context) => TimeUpPopup(
            gameManager: gameManager,
            onRetry: () {
              Navigator.of(context).pop();
              _restartAfterTimeUp(gameManager);
            },
          ),
        );
      });
    }

    // Show popup only when round completed, dialog not shown, and no floating text
    if (gameManager.roundCompleted && !_dialogShown && !_showMatchedWord) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((timestamp) {
        if (!mounted || !gameManager.roundCompleted) return;

        showDialog(
          barrierColor: Colors.black54,
          barrierDismissible: false,
          context: context,
          builder: (context) => ReplayPopup(
            gameManager: gameManager,
            onNextLevel: () {
              if (!mounted) return;

              Navigator.of(context).pop();
              gameManager.nextLevel();

              if (mounted) {
                setState(() {
                  _gridWords.clear();
                  _dialogShown = false;
                  _timeUpDialogShown = false;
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
        // Background
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.fill,
              image: AssetImage('assets/images/background.jpg'),
            ),
          ),
        ),

        // Main content
        SafeArea(
          child: Column(
            children: [
              // Header: home button pinned left, title + timer + retry
              // grouped and centered (Stack so the home button doesn't
              // shift the centered group).
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Title - fixed width, centered
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                            '${gameManager.currentCategoryName} - ${gameManager.currentLevel.difficulty}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),

                        if (gameManager.currentLevel.hasTimer) ...[
                          const SizedBox(width: 12),
                          const TimerDisplay(),
                        ],

                        const SizedBox(width: 12),

                        // Retry button - always visible
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      gradient: LinearGradient(
                                        colors: [Colors.purple.shade300, Colors.blue.shade300],
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          size: 60,
                                          color: Colors.amber,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'Retry Level?',
                                          style: TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Your current progress will be lost.',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            // Cancel button
                                            ElevatedButton.icon(
                                              onPressed: () => Navigator.pop(context),
                                              icon: Icon(Icons.close),
                                              label: Text('Cancel'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.grey.shade700,
                                                foregroundColor: Colors.white,
                                                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                                textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            // Retry button
                                            ElevatedButton.icon(
                                              onPressed: () {
                                                Navigator.pop(context);

                                                // Reset everything
                                                gameManager.retryLevel();

                                                setState(() {
                                                  _gridWords.clear();
                                                  _dialogShown = false;
                                                  _timeUpDialogShown = false;
                                                  _showMatchedWord = false;
                                                  _matchedWord = null;
                                                  _isPreviewPhase = true;
                                                  _gridKey = UniqueKey();
                                                });

                                                _setUp().then((_) {
                                                  if (mounted) {
                                                    _startPreview();
                                                  }
                                                });
                                              },
                                              icon: Icon(Icons.refresh),
                                              label: Text('Retry'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.orange,
                                                foregroundColor: Colors.white,
                                                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                                textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.deepPurple,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Pause button — pinned left, leaves the centered
                    // group above undisturbed. Pauses the timer *before*
                    // the dialog opens, so it never keeps draining while
                    // the player is deciding what to do.
                    Positioned(
                      left: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          tooltip: 'Pause',
                          icon: const Icon(
                            Icons.pause_rounded,
                            color: Colors.deepPurple,
                            size: 28,
                          ),
                          onPressed: () {
                            gameManager.pauseTimer();
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => LeaveGamePopup(
                                onResume: () {
                                  Navigator.of(context).pop();
                                  gameManager.resumeTimer();
                                },
                                onLeave: () {
                                  Navigator.of(context).pop(); // close dialog
                                  Navigator.of(context).pop(); // back to home
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Game grid
              Expanded(
                child: Center(
                  child: _gridWords.isEmpty
                      ? const CircularProgressIndicator()
                      : GridView.builder(
                        key: _gridKey,
                        shrinkWrap: true,
                        padding: EdgeInsets.only(
                          left: widthPadding,
                          right: widthPadding,
                        ),
                        itemCount: _gridWords.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _calculateColumns(),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: size.height * 0.28,
                        ),
                        itemBuilder: (context, index) => WordTile(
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

        // Confetti animation
        ConfettiAnimation(animate: gameManager.roundCompleted),

        // Floating matched word
        if (_showMatchedWord && _matchedWord != null)
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  _matchedWord!,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _setUp() async {
    final gameManager = context.read<GameManager>();

    await populateSourceWords(categoryPath: gameManager.currentCategoryPath);

    final pairsNeeded = gameManager.currentLevel.pairsCount;
    final availablePairs = sourceWords.length;

    final actualPairs = pairsNeeded > availablePairs ? availablePairs : pairsNeeded;
    sourceWords.shuffle();

    if (mounted) {
      setState(() {
        _gridWords.clear();

        for (int i = 0; i < actualPairs; i++) {
          _gridWords.add(sourceWords[i]);
          _gridWords.add(
            Word(
              text: sourceWords[i].text,
              url: sourceWords[i].url,
            ),
          );
        }

        _gridWords.shuffle();
      });
    }
  }

  int _calculateColumns() {
    final gameManager = context.read<GameManager>();
    final idealColumns = gameManager.currentLevel.columns;
    final actualPairs = _gridWords.length ~/ 2;

    if (actualPairs < idealColumns) {
      return actualPairs;
    }
    return idealColumns;
  }
}