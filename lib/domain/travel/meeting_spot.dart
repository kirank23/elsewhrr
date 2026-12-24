import '../discovery/ranking.dart';

typedef Spot = ({double lat, double lng});

/// The exact place guests meet: read from what a host pastes, and checked
/// before it's kept. A wrong spot sends people to the wrong place.
abstract final class MeetingSpot {
  /// Day trips leave the city, but not by more than this.
  static const double maxKmFromCity = 150;

  /// A phone reading vaguer than this can be the next street.
  static const double maxAccuracyM = 50;

  /// A listing without a spot holds the city centre, as the column can't be
  /// empty. Everything that uses a position must ask this first.
  static bool isSet(double lat, double lng, {required double cityLat, required double cityLng}) => lat != cityLat || lng != cityLng;

  static const String _n = r'(-?\d{1,3}(?:\.\d+)?)';

  /// Where the pin is in a Google Maps link. The "@" part is only the middle
  /// of the screen, so it isn't used.
  static final RegExp _pin = RegExp('!3d$_n!4d$_n');
  static final RegExp _query = RegExp('[?&](?:q|query|ll|destination)=(?:loc:)?$_n\\s*,\\s*$_n(?=&|#|\$)');
  static final RegExp _plain = RegExp('^\\(?\\s*$_n\\s*°?\\s*[Nn]?\\s*,\\s*$_n\\s*°?\\s*[Ee]?\\s*\\)?\$');

  /// The spot in [text], or what's wrong with it in words for the host.
  static (Spot?, String?) parse(String text, {required double cityLat, required double cityLng, required String cityName}) {
    var t = text.trim();
    final isLink = t.contains('://') || t.contains('google.') || t.contains('goo.gl');
    if (isLink) {
      try {
        t = Uri.decodeFull(t.replaceAll('+', ' ')).replaceAll(RegExp('%2C', caseSensitive: false), ',');
      } on Object {
        // Read it as it is.
      }
    }
    final m = isLink ? (_pin.allMatches(t).lastOrNull ?? _query.firstMatch(t)) : _plain.firstMatch(t);
    if (m == null) {
      return (null, isLink ? 'This link doesn’t say where the pin is. Copy the two numbers instead.' : 'Paste two numbers, like 19.02371, 72.81654.');
    }
    // Four decimals is about 10 m. One number may have lost its last zeros.
    final decimals = <int>[
      for (final g in <String>[m[1]!, m[2]!]) g.contains('.') ? g.split('.').last.length : 0,
    ];
    if (decimals.every((d) => d < 4)) {
      return (null, 'That’s too rough. Copy the numbers with all their digits.');
    }
    final spot = (lat: double.parse(m[1]!), lng: double.parse(m[2]!));
    final problem = check(spot, cityLat: cityLat, cityLng: cityLng, cityName: cityName);
    return problem == null ? (spot, null) : (null, problem);
  }

  /// What's wrong with [s], or null.
  static String? check(Spot s, {required double cityLat, required double cityLng, required String cityName}) {
    if (!s.lat.isFinite || !s.lng.isFinite || s.lat.abs() > 90 || s.lng.abs() > 180) return 'That isn’t a place on the map.';
    if (!isSet(s.lat, s.lng, cityLat: cityLat, cityLng: cityLng)) return 'That’s the middle of $cityName, not a meeting point.';
    final km = DiscoveryRanking.kmBetween(cityLat, cityLng, s.lat, s.lng);
    return km > maxKmFromCity ? 'That’s ${km.round()} km from $cityName. Check the numbers.' : null;
  }
}
