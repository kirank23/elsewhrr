import '../../data/models/levels.dart';

class LevelProgress {
  const LevelProgress({required this.current, required this.next, required this.xp});

  final Level current;
  final Level? next;
  final int xp;

  int get xpIntoLevel => xp - current.minXp;
  int? get xpForNext => next == null ? null : next!.minXp - current.minXp;
  int? get xpToNext => next == null ? null : next!.minXp - xp;

  /// 0..1 progress to next level (1 at max level).
  double get fraction => next == null ? 1 : xpIntoLevel / xpForNext!;
}

/// Level from `levels.min_xp`.
abstract final class LevelRules {
  static Level levelFor(int xp, List<Level> levels) {
    final sorted = levels.toList()..sort((a, b) => a.minXp.compareTo(b.minXp));
    var current = sorted.first;
    for (final l in sorted) {
      if (xp >= l.minXp) current = l;
    }
    return current;
  }

  static LevelProgress progress(int xp, List<Level> levels) {
    final sorted = levels.toList()..sort((a, b) => a.minXp.compareTo(b.minXp));
    final current = levelFor(xp, sorted);
    final idx = sorted.indexOf(current);
    return LevelProgress(current: current, next: idx + 1 < sorted.length ? sorted[idx + 1] : null, xp: xp);
  }
}
