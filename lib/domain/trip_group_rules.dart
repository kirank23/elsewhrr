import '../core/extensions/datetime_x.dart';

/// When a trip's group chat is open: from 6 pm IST the evening before until a
/// day after it ends.
abstract final class TripGroupRules {
  static const int openingHour = 18;
  static const Duration closesAfter = Duration(days: 1);

  static DateTime opensAt(DateTime startsAt) {
    final day = startsAt.istDate;
    return fromIst(day.year, day.month, day.day - 1, openingHour);
  }

  static DateTime closesAt(DateTime endsAt) => endsAt.add(closesAfter);

  static bool isOpen({required DateTime startsAt, required DateTime endsAt, required DateTime now}) =>
      !now.isBefore(opensAt(startsAt)) && now.isBefore(closesAt(endsAt));
}
