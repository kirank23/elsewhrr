import '../../core/extensions/datetime_x.dart';

/// The cancellation rules a host can pick. Guests see them before they pay, and
/// a booking keeps the rule it was made with.
enum CancellationPolicy {
  flexible('Flexible', 24, 'Full refund until 24 hours before. No cancelling after that. Most popular.'),
  moderate('Moderate', 72, 'Full refund until 3 days before. No cancelling after that.'),
  strict('Strict', 168, 'Full refund until 7 days before. No cancelling after that.'),
  none('No cancellation', null, 'Guests can’t cancel once they’ve paid.');

  const CancellationPolicy(this.label, this.hours, this.summary);

  final String label;

  /// Guests can cancel until this long before the start. Null: never.
  final int? hours;
  final String summary;

  /// Null for a listing with its own older rule.
  static CancellationPolicy? of(int hours, {required bool allowed}) => allowed ? values.where((p) => p.hours == hours).firstOrNull : none;

  /// 24 → "24 hours", 72 → "3 days".
  static String window(int hours) => hours >= 48 && hours % 24 == 0 ? '${hours ~/ 24} days' : '$hours hours';

  /// Whether a paid guest can still do what the host [allowed]: cancel, or move
  /// to another date. The one test for both, in the app and on the server.
  static bool isOpen({required bool allowed, required DateTime startsAt, required int hours, required DateTime now}) =>
      allowed && !now.isAfter(startsAt.subtract(Duration(hours: hours)));

  static const String _noMoving = 'Dates can’t be changed after booking.';

  /// The rules before a date is picked.
  static String sentence(int hours, {required bool canCancel, required bool canMove}) => <String>[
    canCancel ? 'Free cancellation until ${window(hours)} before. After that you can’t cancel.' : 'This host doesn’t allow cancellation.',
    if (!canMove) _noMoving,
  ].join(' ');

  /// The same rules for one session.
  static String forSession(DateTime startsAt, int hours, DateTime now, {required bool canCancel, required bool canMove}) {
    final until = startsAt.subtract(Duration(hours: hours));
    return <String>[
      if (!canCancel)
        'This host doesn’t allow cancellation.'
      else if (now.isAfter(until))
        'Too close to the start to cancel: no refund for this date.'
      else
        '${freeUntil(until, now)}. After that you can’t cancel.',
      if (!canMove) _noMoving,
    ].join(' ');
  }

  static String freeUntil(DateTime until, DateTime now) => 'Free cancellation until ${until.deadline(now)}';
}
