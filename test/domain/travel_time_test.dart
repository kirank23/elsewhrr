import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/domain/discovery/rain_plan.dart';
import 'package:elsewhrr/domain/travel/stations.dart';
import 'package:elsewhrr/domain/travel/travel_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Station at(String id) => MumbaiTrains.byId(id)!;
  TravelEstimate go(String from, String to, {DateTime? arriveBy}) =>
      TravelTime.estimate((at(from).lat, at(from).lng), at(to).lat, at(to).lng, arriveBy: arriveBy);

  test('every stop on a line is a known station, in order', () {
    for (final l in MumbaiTrains.lines) {
      for (var i = 0; i < l.stops.length; i++) {
        expect(MumbaiTrains.byId(l.stops[i].$1), isNotNull, reason: l.stops[i].$1);
        if (i > 0) expect(l.stops[i].$2, greaterThan(l.stops[i - 1].$2), reason: l.stops[i].$1);
      }
    }
    expect(MumbaiTrains.stations.map((s) => s.id).toSet().length, MumbaiTrains.stations.length);
  });

  test('every pair of stations has an estimate, the same both ways give or take', () {
    for (final a in MumbaiTrains.stations) {
      for (final b in MumbaiTrains.stations) {
        final there = go(a.id, b.id).minutes;
        expect(there, inInclusiveRange(5, 300), reason: '${a.name} to ${b.name}');
        expect((there - go(b.id, a.id).minutes).abs(), lessThanOrEqualTo(10), reason: '${a.name} to ${b.name}');
      }
    }
  });

  test('typical journeys come out about right', () {
    for (final (from, to, low, high) in <(String, String, int, int)>[
      ('andheri', 'churchgate', 45, 60),
      ('andheri', 'karjat', 140, 190),
      ('andheri', 'panvel', 85, 130),
      ('thane', 'csmt', 55, 70),
      ('borivali', 'bandra', 30, 45),
    ]) {
      final t = go(from, to);
      expect(t.mode, TravelMode.train, reason: '$from to $to');
      expect(t.minutes, inInclusiveRange(low, high), reason: '$from to $to: ${t.minutes}');
    }
  });

  test('from anywhere, with the way to the station counted', () {
    final t = TravelTime.estimate((19.1290, 72.8330), at('churchgate').lat, at('churchgate').lng);
    expect(t.mode, TravelMode.train);
    expect(t.minutes, greaterThan(go('andheri', 'churchgate').minutes));
    expect(t.minutes, lessThan(90));
  });

  test('close by is on foot', () {
    final t = TravelTime.estimate((at('mahim').lat, at('mahim').lng), 19.0407, 72.8460);
    expect(t.mode, TravelMode.walk);
    expect(t.minutes, 5);
  });

  test('trains don’t count while they aren’t running', () {
    expect(go('andheri', 'panvel', arriveBy: fromIst(2025, 12, 13, 7)).mode, TravelMode.train);
    expect(go('andheri', 'panvel', arriveBy: fromIst(2025, 12, 13, 4)).mode, TravelMode.road);
  });

  test('durations read well', () {
    expect(const TravelEstimate(45, TravelMode.train).duration, '45 min');
    expect(const TravelEstimate(60, TravelMode.train).duration, '1 h');
    expect(const TravelEstimate(135, TravelMode.train).duration, '2 h 15 min');
  });

  test('outdoor listings need a rain plan; every choice is explained', () {
    expect(RainPlan.isMissing('treks', null), isTrue);
    expect(RainPlan.isMissing('treks', ' '), isTrue);
    expect(RainPlan.isMissing('treks', RainPlan.moveDate), isFalse);
    expect(RainPlan.isMissing('workshops', null), isFalse);
    for (final c in RainPlan.choices) {
      expect(RainPlan.explain(c).$2, isNotNull);
    }
    expect(RainPlan.explain('We switch to the museum'), ('We switch to the museum', null));
    expect(RainPlan.isSeason(DateTime.utc(2026, 7)), isTrue);
    expect(RainPlan.isSeason(DateTime.utc(2025, 12)), isFalse);
  });
}
