import '../../core/extensions/datetime_x.dart';

/// When Home shows the month in numbers: its last 3 days, and the first 3 days
/// of the next month.
abstract final class WrappedWindow {
  static const int days = 3;

  /// The first moment of the month to wrap up, or null in between.
  static DateTime? monthFor(DateTime now) {
    final d = now.ist;
    if (d.day <= days) return fromIst(d.year, d.month - 1, 1);
    final last = DateTime.utc(d.year, d.month + 1, 0).day;
    return d.day > last - days ? fromIst(d.year, d.month, 1) : null;
  }
}
