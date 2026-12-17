import '../../core/extensions/datetime_x.dart';

/// Hosts are paid every Friday at 10 am IST, for sessions that ended at least
/// [waitHours] earlier.
abstract final class PayoutSchedule {
  static const int payHour = 10;

  /// The Friday that pays for a session ending at [endsAt].
  static DateTime releaseAt(DateTime endsAt, {int waitHours = 24}) {
    final ready = endsAt.add(Duration(hours: waitHours));
    final d = ready.ist;
    final friday = fromIst(d.year, d.month, d.day + (DateTime.friday - d.weekday) % 7, payHour);
    return friday.isBefore(ready) ? friday.add(const Duration(days: 7)) : friday;
  }
}
