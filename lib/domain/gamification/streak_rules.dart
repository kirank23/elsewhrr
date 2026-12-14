/// Streak state independent of storage.
class StreakState {
  const StreakState({required this.currentMonths, required this.bestMonths, required this.lastMonth, required this.freezesLeft});

  final int currentMonths;
  final int bestMonths;

  /// First day of the last month with a check-in (IST calendar), or null.
  final DateTime? lastMonth;
  final int freezesLeft;

  @override
  bool operator ==(Object other) =>
      other is StreakState &&
      other.currentMonths == currentMonths &&
      other.bestMonths == bestMonths &&
      other.lastMonth == lastMonth &&
      other.freezesLeft == freezesLeft;

  @override
  int get hashCode => Object.hash(currentMonths, bestMonths, lastMonth, freezesLeft);

  @override
  String toString() => 'StreakState($currentMonths, best $bestMonths, last $lastMonth, freezes $freezesLeft)';
}

/// Monthly streak: ≥ 1 check-in per calendar month (Asia/Kolkata); one
/// freeze per year is auto-used to bridge a single missed month.
abstract final class StreakRules {
  static const Duration ist = Duration(hours: 5, minutes: 30);

  /// First day of the IST calendar month containing [utc].
  static DateTime monthOf(DateTime utc) {
    final i = utc.toUtc().add(ist);
    return DateTime.utc(i.year, i.month);
  }

  static int monthsBetween(DateTime a, DateTime b) => (b.year - a.year) * 12 + (b.month - a.month);

  /// Applies a check-in at [at].
  static StreakState onCheckIn(StreakState s, DateTime at) {
    final month = monthOf(at);
    if (s.lastMonth == null) {
      return StreakState(currentMonths: 1, bestMonths: s.bestMonths < 1 ? 1 : s.bestMonths, lastMonth: month, freezesLeft: s.freezesLeft);
    }
    final gap = monthsBetween(s.lastMonth!, month);
    if (gap <= 0) return s; // same month (or out-of-order event)
    int current;
    var freezes = _freezesIn(s, month);
    if (gap == 1) {
      current = s.currentMonths + 1;
    } else if (gap == 2 && freezes > 0) {
      freezes -= 1;
      current = s.currentMonths + 1;
    } else {
      current = 1;
    }
    return StreakState(
      currentMonths: current,
      bestMonths: current > s.bestMonths ? current : s.bestMonths,
      lastMonth: month,
      freezesLeft: freezes,
    );
  }

  /// The streak as displayed at [now]: broken if more than one month has
  /// passed with no check-in and no freeze left to bridge it.
  static int displayMonths(StreakState s, DateTime now) {
    if (s.lastMonth == null) return 0;
    final gap = monthsBetween(s.lastMonth!, monthOf(now));
    if (gap <= 1) return s.currentMonths;
    if (gap == 2 && _freezesIn(s, monthOf(now)) > 0) return s.currentMonths;
    return 0;
  }

  /// Freezes available in [month]'s calendar year: one fresh freeze per year.
  static int _freezesIn(StreakState s, DateTime month) {
    if (s.lastMonth != null && month.year > s.lastMonth!.year && s.freezesLeft < 1) return 1;
    return s.freezesLeft;
  }
}
