import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class ConfettiAnimation extends StatefulWidget {
  const ConfettiAnimation({required this.animate, super.key});

  final bool animate;

  @override
  State<ConfettiAnimation> createState() => _ConfettiAnimationState();
}

class _ConfettiAnimationState extends State<ConfettiAnimation> {

  final _controller = ConfettiController(
    duration: Duration(milliseconds: 1500),
  );

  @override
  void didUpdateWidget(covariant ConfettiAnimation oldWidget) {
    if (widget.animate && !oldWidget.animate) {
      _controller.play();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(0, -1.50),
      child: ConfettiWidget(
        maximumSize: Size(30, 100),
        minimumSize: Size(10, 30),
        gravity: 0.50,
        blastDirectionality: BlastDirectionality.explosive,
        numberOfParticles: 60,
        confettiController: _controller,
      ),
    );
  }
}