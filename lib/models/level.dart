class Level {
  final int columns;
  final int rows;
  final String difficulty;
  final int pairsCount;
  final int flipAnimationDuration; // milliseconds for flip animation
  final int previewDuration; // seconds to show cards at start

  Level({
    required this.columns,
    required this.rows,
    required this.difficulty,
    required this.flipAnimationDuration,
    required this.previewDuration,
  }) : pairsCount = (columns * rows) ~/ 2;
}
