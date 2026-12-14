/// One Star Host criterion with progress toward it.
class StarCriterion {
  const StarCriterion({required this.key, required this.label, required this.targetLabel, required this.currentLabel, required this.progress});

  final String key;
  final String label;
  final String targetLabel;
  final String currentLabel;

  /// 0..1 (1 = met).
  final double progress;

  bool get met => progress >= 1;
}

/// Star Host: rating ≥ 4.8, cancellations ≤ 1%, replies ≤ 10 min, 3,000 guests.
abstract final class StarHostRules {
  static const double minRating = 4.8;
  static const int maxCancellationBps = 100;
  static const int maxReplyMinutes = 10;
  static const int minGuests = 3000;

  static List<StarCriterion> criteria({
    required double ratingAvg,
    required int cancellationRateBps,
    required int replyMinutesAvg,
    required int guestsHosted,
  }) {
    double clamp(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
    return <StarCriterion>[
      StarCriterion(
        key: 'rating',
        label: 'Average rating',
        targetLabel: '${minRating.toStringAsFixed(1)}+',
        currentLabel: ratingAvg.toStringAsFixed(2),
        progress: clamp(ratingAvg / minRating),
      ),
      StarCriterion(
        key: 'cancellations',
        label: 'Host cancellations',
        targetLabel: '1% or less',
        currentLabel: '${(cancellationRateBps / 100).toStringAsFixed(1)}%',
        progress: cancellationRateBps <= maxCancellationBps ? 1 : clamp(maxCancellationBps / cancellationRateBps),
      ),
      StarCriterion(
        key: 'replies',
        label: 'Reply time',
        targetLabel: '$maxReplyMinutes min or less',
        currentLabel: '$replyMinutesAvg min',
        progress: replyMinutesAvg <= maxReplyMinutes ? 1 : clamp(maxReplyMinutes / replyMinutesAvg),
      ),
      StarCriterion(
        key: 'guests',
        label: 'Guests hosted',
        targetLabel: '$minGuests',
        currentLabel: '$guestsHosted',
        progress: clamp(guestsHosted / minGuests),
      ),
    ];
  }

  /// Average progress across criteria (0..1).
  static double overall(List<StarCriterion> c) => c.fold<double>(0, (a, x) => a + x.progress) / c.length;

  static bool qualifies(List<StarCriterion> c) => c.every((x) => x.met);
}
