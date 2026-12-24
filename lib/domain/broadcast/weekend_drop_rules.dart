import '../../core/extensions/datetime_x.dart';

/// When marketing messages may go out (DPDP and TRAI quiet hours).
abstract final class WeekendDropRules {
  /// Nothing is sent from 9 pm to 9 am, India time.
  static const int quietFrom = 21;
  static const int quietUntil = 9;

  /// People who booked this recently can be left out.
  static const Duration recentBooking = Duration(days: 14);

  static bool isQuiet(DateTime t) {
    final h = t.ist.hour;
    return h >= quietFrom || h < quietUntil;
  }

  /// The times the admin page offers: Friday 6 pm, Saturday 10 am and
  /// Sunday 10 am, for the next week, all outside quiet hours.
  static List<DateTime> sendTimes(DateTime now) {
    final d = now.ist;
    final out = <DateTime>[];
    for (int i = 0; i < 8; i++) {
      final day = fromIst(d.year, d.month, d.day + i);
      final hour = switch (day.ist.weekday) {
        DateTime.friday => 18,
        DateTime.saturday || DateTime.sunday => 10,
        _ => null,
      };
      if (hour == null) continue;
      final t = fromIst(d.year, d.month, d.day + i, hour);
      if (t.isAfter(now)) out.add(t);
    }
    return out.take(3).toList();
  }
}
