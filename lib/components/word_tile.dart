import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:juegos_app/animation/flip_animation.dart';
import 'package:juegos_app/managers/game_manager.dart';
import 'package:juegos_app/animation/matched_animation.dart';
import 'package:juegos_app/animation/spin_animation.dart';
import 'package:juegos_app/models/word.dart';
import 'package:provider/provider.dart';

class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.index,
    required this.word,
    this.forceReveal = false,
  });

  final int index;
  final Word word;
  final bool forceReveal;

  @override
  Widget build(BuildContext context) {
    return SpinAnimation(
      child: Consumer<GameManager>(
        builder: (_, notifier, __) {
          bool animate = checkAnimationRun(notifier);

          return GestureDetector(
            onTap: () {
              print(index);
              if (!forceReveal &&
                  !notifier.ignoreTaps &&
                  !notifier.answeredWords.contains(index) &&
                  !notifier.tappedWords.containsKey(index)) {
                notifier.tileTapped(index: index, word: word);
              }
            },
            child: FlipAnimation(
              delay: notifier.reverseFlip ? 1500 : 0,
              reverse: notifier.reverseFlip,
              onAnimationCompleted: (isForward) {
                print('call back $isForward');
                notifier.onAnimationCompleted(isForward: isForward);
              },
              animate: animate,
              startRevealed: forceReveal,
              animationDuration: notifier.currentLevel.flipAnimationDuration,
              word: MatchedAnimation(
                numberOfWordsAnswered: notifier.answeredWords.length,
                animate: notifier.answeredWords.contains(index),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  child:
                      word.url.isEmpty
                          ? Center(
                            child: Text(
                              word.text,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                          : word.url.toLowerCase().endsWith('.svg')
                          ? SvgPicture.asset(word.url, fit: BoxFit.contain)
                          : Image.asset(word.url, fit: BoxFit.contain),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool checkAnimationRun(GameManager notifier) {
    bool animate = false;

    if (notifier.canFlip) {
      // Animate if this card was tapped (exists in tappedWords)
      if (notifier.tappedWords.containsKey(index)) {
        animate = true;
      }
      // Also animate for reverse flip
      if (notifier.reverseFlip && notifier.tappedWords.containsKey(index)) {
        animate = true;
      }
    }
    return animate;
  }
}
