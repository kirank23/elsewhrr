import '../core/extensions/datetime_x.dart';
import 'trip_group_rules.dart';

/// When a guest is reminded about a trip: 6 pm IST the evening before, with
/// the group chat. Someone who books later than that hears 2 hours before the
/// start. Closer than that, there's nothing left to remind them of.
abstract final class TripReminder {
  static const Duration lateNotice = Duration(hours: 2);

  static DateTime? at(DateTime startsAt, {required DateTime bookedAt}) {
    final evening = TripGroupRules.opensAt(startsAt);
    if (bookedAt.isBefore(evening)) return evening;
    final late = startsAt.subtract(lateNotice);
    return bookedAt.isBefore(late) ? late : null;
  }

  /// "the evening before" or "2 hours before". Null when there won't be one.
  static String? words(DateTime startsAt, {required DateTime bookedAt}) => switch (at(startsAt, bookedAt: bookedAt)) {
    null => null,
    final t when t == TripGroupRules.opensAt(startsAt) => 'the evening before',
    _ => '2 hours before',
  };

  /// "Your trip" is on Home from the day before (IST) until it ends.
  static bool onHome({required DateTime startsAt, required DateTime endsAt, required DateTime now}) =>
      startsAt.istDate.difference(now.istDate).inDays <= 1 && now.isBefore(endsAt);

  static const Duration hostUpdatesFrom = Duration(hours: 3);

  /// Hosts can say where they are from 3 hours before the start.
  static bool hostCanUpdate({required DateTime startsAt, required DateTime endsAt, required DateTime now}) =>
      !now.isBefore(startsAt.subtract(hostUpdatesFrom)) && now.isBefore(endsAt);
}
