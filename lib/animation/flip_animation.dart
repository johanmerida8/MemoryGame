import 'dart:math';
import 'package:flutter/material.dart';

class FlipAnimation extends StatefulWidget {
  const FlipAnimation({
    super.key,
    required this.word,
    required this.animate,
    required this.reverse,
    required this.onAnimationCompleted,
    this.delay = 0,
    this.startRevealed = false,
    this.animationDuration = 1200, // Default duration
  });

  final Widget word;
  final bool animate;
  final bool reverse;
  final Function(bool) onAnimationCompleted;
  final int delay;
  final bool startRevealed;
  final int animationDuration; // Milliseconds for animation

  @override
  State<FlipAnimation> createState() => _FlipAnimationState();
}

class _FlipAnimationState extends State<FlipAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _hasAnimated = false; // Track if animation has been triggered
  bool _isPreviewFlip = false; // Track if this is a preview-related flip

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: widget.animationDuration),
      vsync: this,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        print('animation completed forward');
        // Only call callback if not a preview flip
        if (!_isPreviewFlip) {
          widget.onAnimationCompleted.call(true);
        }
      }
      if (status == AnimationStatus.dismissed) {
        print('animation completed reverse');
        // Only call callback if not a preview flip
        if (!_isPreviewFlip) {
          widget.onAnimationCompleted.call(false);
        }
        // Reset preview flag after preview ends
        _isPreviewFlip = false;
      }
    });

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.bounceInOut));

    // Start revealed if in preview phase
    if (widget.startRevealed) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant FlipAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle preview phase ending - flip cards back to hidden
    if (oldWidget.startRevealed &&
        !widget.startRevealed &&
        _controller.value == 1.0) {
      _isPreviewFlip = true; // Mark this as a preview flip
      _controller.reverse();
      return;
    }

    // Reset animation flag if reverse direction changes
    if (widget.reverse != oldWidget.reverse) {
      _hasAnimated = false;
    }

    // Only animate if we haven't already animated for this state
    if (widget.animate && !_hasAnimated) {
      _hasAnimated = true; // Mark as animated

      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) {
          if (widget.reverse) {
            _controller.reverse();
          } else {
            _controller.reset();
            _controller.forward();
          }
        }
      });
    }

    // Reset the flag when animate becomes false
    if (!widget.animate && oldWidget.animate) {
      _hasAnimated = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, child) => Transform(
            alignment: Alignment.center,
            transform:
                Matrix4.identity()
                  ..rotateY(_animation.value * pi)
                  ..setEntry(3, 2, 0.005),
            child:
                _controller.value >= 0.50
                    ? widget.word
                    : Container(
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.question_mark,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
          ),
    );
  }
}
