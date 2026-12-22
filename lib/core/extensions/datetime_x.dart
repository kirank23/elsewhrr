import 'package:intl/intl.dart';

/// Asia/Kolkata is UTC+05:30 all year (no DST).
const Duration istOffset = Duration(hours: 5, minutes: 30);

extension DateTimeX on DateTime {
  /// Wall-clock time in Asia/Kolkata, as a UTC-flagged DateTime whose fields
  /// read as IST (use only for display and calendar maths).
  DateTime get ist => toUtc().add(istOffset);

  /// IST calendar date at midnight (fields only).
  DateTime get istDate {
    final i = ist;
    return DateTime.utc(i.year, i.month, i.day);
  }

  /// "Sat 20 Dec · 6:00 am"
  String get dayTime => '${DateFormat('EEE d MMM', 'en_US').format(ist)} · $time';

  /// "6:00 am"
  String get time => DateFormat('h:mm a', 'en_US').format(ist).toLowerCase();

  /// "Sat 20 Dec"
  String get dayMonth => DateFormat('EEE d MMM', 'en_US').format(ist);

  /// "20 Dec 2026"
  String get longDate => DateFormat('d MMM y', 'en_US').format(ist);

  /// "Dec 2026"
  String get monthYear => DateFormat('MMM y', 'en_US').format(ist);

  /// "Sat"
  String get weekdayName => DateFormat('EEE', 'en_US').format(ist);

  /// "Fri 6:00 am"
  String get weekdayTime => '$weekdayName $time';

  /// A cut-off, as short as it can be: "Fri 6 am", or "Fri 19 Dec, 6 am" once
  /// the weekday alone would be unclear.
  String deadline(DateTime now) {
    final t = time.replaceFirst(':00', '');
    return istDate.difference(now.istDate).inDays < 7 ? '$weekdayName $t' : '$dayMonth, $t';
  }

  /// "Sat 6:00 am" in the coming week, with the date after that.
  String shortTime(DateTime now) => istDate.difference(now.istDate).inDays < 7 ? weekdayTime : dayTime;

  bool isSameIstDay(DateTime other) => istDate == other.istDate;

  /// "10 am" or "10:30 am", in India time.
  String get hourTime => DateFormat(ist.minute == 0 ? 'h a' : 'h:mm a', 'en_US').format(ist).toLowerCase();

  /// "Fri · 10 am", or "Today · 10 am" when it is on [now]'s day.
  String nextOn(DateTime now) => '${isSameIstDay(now) ? 'Today' : weekdayName} · $hourTime';
}

/// Builds a UTC instant from an IST wall-clock time.
DateTime fromIst(int year, int month, int day, [int hour = 0, int minute = 0]) => DateTime.utc(year, month, day, hour, minute).subtract(istOffset);

/// Human relative time: "just now", "5 min ago", "3 h ago", "2 days ago", else date.
String timeAgo(DateTime then, DateTime now) {
  final d = now.difference(then);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 7) return d.inDays == 1 ? 'yesterday' : '${d.inDays} days ago';
  return then.longDate;
}

/// "1h 20m", "14m 05s", "2 days".
String formatCountdown(Duration d) {
  if (d.isNegative) return '0m';
  if (d.inDays >= 2) return '${d.inDays} days';
  if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes.remainder(60).toString().padLeft(2, '0')}m';
  return '${d.inMinutes}m ${d.inSeconds.remainder(60).toString().padLeft(2, '0')}s';
}

/// "14:52", "1:58:40".
String formatClock(Duration d) {
  if (d.isNegative) return '0:00';
  String two(int n) => n.toString().padLeft(2, '0');
  final s = two(d.inSeconds.remainder(60));
  return d.inHours >= 1 ? '${d.inHours}:${two(d.inMinutes.remainder(60))}:$s' : '${d.inMinutes}:$s';
}

/// "3 h", "1 h 30 min", "45 min", "2 days".
String formatDurationMinutes(int minutes) {
  if (minutes >= 24 * 60 && minutes % (24 * 60) == 0) {
    final days = minutes ~/ (24 * 60);
    return days == 1 ? '1 day' : '$days days';
  }
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m min';
}

/// The UTC instant of midnight IST on [t]'s IST calendar day.
DateTime startOfIstDay(DateTime t) {
  final d = t.istDate;
  return fromIst(d.year, d.month, d.day);
}
