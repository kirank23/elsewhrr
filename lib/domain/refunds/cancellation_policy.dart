import '../../core/extensions/datetime_x.dart';

/// The three cancellation rules a host can pick. Guests see them before they
/// pay, and a booking keeps the rule it was made with.
enum CancellationPolicy {
  flexible('Flexible', 24, 0, 'Free cancellation until 24 hours before, then no refund. Most popular.'),
  moderate('Moderate', 72, 50, 'Free cancellation until 3 days before, then 50% back.'),
  strict('Strict', 168, 0, 'Free cancellation until 7 days before, then no refund.');

  const CancellationPolicy(this.label, this.hours, this.lateRefundPercent, this.summary);

  final String label;

  /// Free cancellation until this long before the start.
  final int hours;

  /// What a guest gets back after that.
  final int lateRefundPercent;
  final String summary;

  /// Null for a listing with its own older rule.
  static CancellationPolicy? of(int hours, int lateRefundPercent) =>
      values.where((p) => p.hours == hours && p.lateRefundPercent == lateRefundPercent).firstOrNull;

  /// 24 → "24 hours", 72 → "3 days".
  static String window(int hours) => hours >= 48 && hours % 24 == 0 ? '${hours ~/ 24} days' : '$hours hours';

  /// The rule before a date is picked: "Free cancellation until 24 hours
  /// before, then no refund."
  static String sentence(int hours, int lateRefundPercent) => 'Free cancellation until ${window(hours)} before, then ${after(lateRefundPercent)}.';

  /// The same rule for one session: "Free cancellation until Fri 6 am, then no
  /// refund."
  static String forSession(DateTime startsAt, int hours, int lateRefundPercent, DateTime now) {
    final until = startsAt.subtract(Duration(hours: hours));
    return until.isAfter(now)
        ? '${freeUntil(until, now)}, then ${after(lateRefundPercent)}.'
        : 'Free cancellation has ended for this date: ${after(lateRefundPercent)}${lateRefundPercent > 0 ? ' if you cancel' : ''}.';
  }

  static String freeUntil(DateTime until, DateTime now) => 'Free cancellation until ${until.deadline(now)}';

  static String after(int lateRefundPercent) => lateRefundPercent > 0 ? '$lateRefundPercent% back' : 'no refund';
}
