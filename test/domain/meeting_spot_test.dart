import 'package:elsewhrr/domain/travel/meeting_spot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  (Spot?, String?) parse(String t) => MeetingSpot.parse(t, cityLat: 19.076, cityLng: 72.8777, cityName: 'Mumbai');
  const spot = (lat: 19.02371, lng: 72.81654);

  test('reads numbers and links that name the pin', () {
    for (final t in <String>[
      '19.02371, 72.81654',
      ' (19.02371,72.81654) ',
      '19.02371° N, 72.81654° E',
      'https://www.google.com/maps/search/?api=1&query=19.02371,72.81654',
      'https://www.google.com/maps/search/?api=1&query=19.02371%2C72.81654',
      'https://maps.google.com/?q=19.02371,72.81654&z=17',
      'https://www.google.com/maps/place/Worli+Fort/@19.5,72.1,17z/data=!3m1!4b1!4m6!3m5!1s0x0:0x0!8m2!3d19.02371!4d72.81654!16s',
    ]) {
      expect(parse(t), (spot, null), reason: t);
    }
  });

  test('refuses anything that could be the wrong place', () {
    for (final t in <String>[
      'https://maps.app.goo.gl/abc123', // short links hide the pin
      'https://www.google.com/maps/@19.02371,72.81654,17z', // only the middle of the screen
      'Worli Fort',
      '19.02371',
      '19.02, 72.81', // a kilometre wide
      '72.81654, 19.02371', // swapped
      '-19.02371, 72.81654',
      '28.61390, 77.20900', // Delhi
      '19.0760, 72.8777', // the city centre
      '999.12345, 72.81654',
    ]) {
      final (s, problem) = parse(t);
      expect(s, isNull, reason: t);
      expect(problem, isNotEmpty, reason: t);
    }
  });
}
