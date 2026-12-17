import 'dart:math' as math;

import '../../core/extensions/datetime_x.dart';
import '../discovery/ranking.dart';
import 'stations.dart';

enum TravelMode {
  walk('on foot'),
  train('by train'),
  road('by road');

  const TravelMode(this.label);

  final String label;
}

class TravelEstimate {
  const TravelEstimate(this.minutes, this.mode);

  /// Rounded to 5 minutes.
  final int minutes;
  final TravelMode mode;

  String get duration {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return h == 0 ? '$m min' : (m == 0 ? '$h h' : '$h h $m min');
  }
}

/// Door-to-door estimates worked out on the phone: typical train times, plus a
/// walk or an auto at each end. Not live, so the app always says "about".
abstract final class TravelTime {
  /// "Near a station": about 12 minutes on foot.
  static const double nearStationKm = 0.75;
  static const double _walkKm = 1.2;
  static const double _nearbyKm = 1.5;

  /// Streets are longer than a straight line.
  static const double _detour = 1.3;
  static const double _walkMinPerKm = 12;
  static const int _wait = 5;
  static const int _change = 8;

  /// No trains in between (IST hours).
  static const double _lastTrain = 1;
  static const double _firstTrain = 4.25;

  static double _km(Station s, double lat, double lng) => DiscoveryRanking.kmBetween(s.lat, s.lng, lat, lng);

  static (Station, double)? nearest(String citySlug, double lat, double lng) {
    (Station, double)? best;
    for (final s in MumbaiTrains.of(citySlug)) {
      final km = _km(s, lat, lng);
      if (best == null || km < best.$2) best = (s, km);
    }
    return best;
  }

  static bool isNearStation(String citySlug, double lat, double lng) => (nearest(citySlug, lat, lng)?.$2 ?? double.infinity) <= nearStationKm;

  /// Between two points. With [arriveBy], trains only count when they run early
  /// enough to get there.
  static TravelEstimate estimate((double lat, double lng) from, double lat, double lng, {DateTime? arriveBy}) {
    final direct = DiscoveryRanking.kmBetween(from.$1, from.$2, lat, lng);
    if (direct <= _walkKm) return TravelEstimate(_round(_walk(direct)), TravelMode.walk);
    final road = _road(direct);
    var train = double.infinity;
    final ends = _stationsNear(lat, lng);
    for (final (board, toBoard) in _stationsNear(from.$1, from.$2)) {
      final reach = _reach(board.id);
      for (final (alight, fromAlight) in ends) {
        if (board.id == alight.id) continue;
        train = math.min(train, _stretch(toBoard) + _wait + reach[alight.id]! + _stretch(fromAlight));
      }
    }
    final usesTrain = train <= road && (arriveBy == null || _trainsRun(arriveBy, train));
    return usesTrain ? TravelEstimate(_round(train), TravelMode.train) : TravelEstimate(_round(road), TravelMode.road);
  }

  /// The closest station, and others not much further. The nearest isn't always
  /// the quickest, but a long auto ride to another line isn't "by train".
  static List<(Station, double)> _stationsNear(double lat, double lng) {
    final all = <(Station, double)>[for (final s in MumbaiTrains.stations) (s, _km(s, lat, lng))];
    final closest = all.map((s) => s.$2).reduce(math.min);
    return all.where((s) => s.$2 <= closest + _nearbyKm).toList();
  }

  static double _walk(double km) => km * _detour * _walkMinPerKm;

  /// On foot when it's short, else an auto.
  static double _stretch(double km) => km <= _walkKm ? _walk(km) : 5 + km * _detour * 3.5;

  /// City traffic for the first 20 km, highway after that.
  static double _road(double km) {
    final d = km * _detour;
    return 5 + math.min(d, 20) * 3.5 + math.max(0, d - 20) * 1.8;
  }

  static int _round(double minutes) => math.max(5, (minutes / 5).round() * 5);

  static bool _trainsRun(DateTime arriveBy, double minutes) {
    final leave = arriveBy.subtract(Duration(minutes: minutes.ceil())).ist;
    final hour = leave.hour + leave.minute / 60;
    return hour < _lastTrain || hour >= _firstTrain;
  }

  static final Map<String, Map<String, int>> _cache = <String, Map<String, int>>{};

  /// Minutes by train to every station, with time to change lines.
  static Map<String, int> _reach(String from) => _cache.putIfAbsent(from, () {
    final best = <String, int>{from: 0};
    // Each pass allows one more train; the network never needs more than 4.
    for (var pass = 0; pass < 4; pass++) {
      final next = <String, int>{...best};
      for (final line in MumbaiTrains.lines) {
        for (final (board, at) in line.stops) {
          final soFar = best[board];
          if (soFar == null) continue;
          for (final (alight, then) in line.stops) {
            final total = soFar + (board == from ? 0 : _change) + (then - at).abs();
            if (alight != board && total < (next[alight] ?? 1 << 30)) next[alight] = total;
          }
        }
      }
      best.addAll(next);
    }
    return best;
  });
}
