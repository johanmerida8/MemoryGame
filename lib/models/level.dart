class Level {
  final int columns;
  final int rows;
  final String difficulty;
  final int pairsCount;
  final int flipAnimationDuration; // milliseconds for flip animation
  final int previewDuration; // seconds to show cards at start

  // Timer fields. Kept as a flag (rather than always assuming true) in
  // case you ever want an untimed practice mode again — right now every
  // level sets hasTimer: true.
  final bool hasTimer;
  final int startingSeconds;
  final int bonusPerMatch;

  Level({
    required this.columns,
    required this.rows,
    required this.difficulty,
    required this.flipAnimationDuration,
    required this.previewDuration,
    this.hasTimer = true,
    this.startingSeconds = 0,
    this.bonusPerMatch = 0,
  }) : pairsCount = (columns * rows) ~/ 2;
}

/// Fixed, fair timer values for every level — no age selection needed.
/// Starting time gets tighter as difficulty goes up; every correct match
/// adds a few seconds back. Tweak the numbers here if you want to adjust
/// the curve later.
List<Level> buildLevels() {
  return [
    Level(
      columns: 3,
      rows: 2,
      difficulty: 'Beginner',
      flipAnimationDuration: 1200,
      previewDuration: 5,
      startingSeconds: 60,
      bonusPerMatch: 3,
    ),
    Level(
      columns: 4,
      rows: 2,
      difficulty: 'Intermediate',
      flipAnimationDuration: 1000,
      previewDuration: 5,
      startingSeconds: 50,
      bonusPerMatch: 3,
    ),
    Level(
      columns: 5,
      rows: 2,
      difficulty: 'Advanced',
      flipAnimationDuration: 900,
      previewDuration: 6,
      startingSeconds: 45,
      bonusPerMatch: 3,
    ),
    Level(
      columns: 6,
      rows: 2,
      difficulty: 'Mastery',
      flipAnimationDuration: 800,
      previewDuration: 7,
      startingSeconds: 40,
      bonusPerMatch: 3,
    ),
  ];
}