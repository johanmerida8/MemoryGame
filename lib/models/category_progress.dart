class CategoryProgress {
  final int levelIndex;       // current resume position — tracked normally
  final bool masteryUnlocked; // allowed to play Mastery without re-prompting
  final bool everMastered;    // permanent badge — once true, stays true forever

  const CategoryProgress({
    this.levelIndex = 0,
    this.masteryUnlocked = false,
    this.everMastered = false,
  });

  Map<String, dynamic> toJson() => {
        'levelIndex': levelIndex,
        'masteryUnlocked': masteryUnlocked,
        'everMastered': everMastered,
      };

  factory CategoryProgress.fromJson(Map<String, dynamic> json) {
    final levelIndex = json['levelIndex'] as int? ?? 0;
    final masteryUnlocked = json['masteryUnlocked'] as bool? ?? false;

    // Migrates saves from before "everMastered" existed: if an older save
    // already shows sitting at Mastery with it unlocked, treat that as
    // having earned the permanent badge (Mastery is always index 3 here).
    final everMastered = json['everMastered'] as bool? ?? (levelIndex == 3 && masteryUnlocked);

    return CategoryProgress(
      levelIndex: levelIndex,
      masteryUnlocked: masteryUnlocked,
      everMastered: everMastered,
    );
  }
}