import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/domain/trip_reminder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Saturday, 6 am in Mumbai.
  final start = fromIst(2026, 12, 19, 6);
  final end = fromIst(2026, 12, 19, 9);

  test('the evening before, or 2 hours before for late bookings', () {
    expect(TripReminder.at(start, bookedAt: fromIst(2026, 12, 15, 12)), fromIst(2026, 12, 18, 18));
    expect(TripReminder.words(start, bookedAt: fromIst(2026, 12, 15, 12)), 'the evening before');
    expect(TripReminder.at(start, bookedAt: fromIst(2026, 12, 18, 18)), fromIst(2026, 12, 19, 4));
    expect(TripReminder.words(start, bookedAt: fromIst(2026, 12, 18, 23)), '2 hours before');
    expect(TripReminder.at(start, bookedAt: fromIst(2026, 12, 19, 4, 30)), isNull);
  });

  test('on Home from midnight the day before until the end', () {
    bool at(DateTime now) => TripReminder.onHome(startsAt: start, endsAt: end, now: now);
    expect(at(fromIst(2026, 12, 17, 23, 59)), isFalse);
    expect(at(fromIst(2026, 12, 18)), isTrue);
    expect(at(fromIst(2026, 12, 19, 8, 59)), isTrue);
    expect(at(end), isFalse);
  });

  test('hosts can update guests from 3 hours before until the end', () {
    bool at(DateTime now) => TripReminder.hostCanUpdate(startsAt: start, endsAt: end, now: now);
    expect(at(fromIst(2026, 12, 19, 2, 59)), isFalse);
    expect(at(fromIst(2026, 12, 19, 3)), isTrue);
    expect(at(end), isFalse);
  });
}
