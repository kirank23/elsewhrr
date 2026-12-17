/// A suburban railway station.
class Station {
  const Station(this.id, this.name, this.lat, this.lng);

  final String id;
  final String name;
  final double lat;
  final double lng;
}

/// Stations in order, with typical minutes from the first one.
class TrainLine {
  const TrainLine(this.name, this.stops);

  final String name;
  final List<(String stationId, int minutes)> stops;
}

/// The Mumbai suburban network. Positions and times are approximate; only the
/// stations people change at or meet at are here.
abstract final class MumbaiTrains {
  static const String citySlug = 'mumbai';

  static const List<Station> stations = <Station>[
    Station('churchgate', 'Churchgate', 18.9353, 72.8272),
    Station('marine-lines', 'Marine Lines', 18.9447, 72.8236),
    Station('charni-road', 'Charni Road', 18.9519, 72.8186),
    Station('grant-road', 'Grant Road', 18.9638, 72.8162),
    Station('mumbai-central', 'Mumbai Central', 18.9696, 72.8194),
    Station('mahalaxmi', 'Mahalaxmi', 18.9826, 72.8242),
    Station('lower-parel', 'Lower Parel', 18.9954, 72.8302),
    Station('prabhadevi', 'Prabhadevi', 19.0075, 72.8361),
    Station('dadar', 'Dadar', 19.0186, 72.8431),
    Station('mahim', 'Mahim', 19.0405, 72.8466),
    Station('bandra', 'Bandra', 19.0546, 72.8406),
    Station('khar-road', 'Khar Road', 19.0695, 72.8400),
    Station('santacruz', 'Santacruz', 19.0817, 72.8415),
    Station('vile-parle', 'Vile Parle', 19.0995, 72.8440),
    Station('andheri', 'Andheri', 19.1197, 72.8464),
    Station('jogeshwari', 'Jogeshwari', 19.1363, 72.8488),
    Station('goregaon', 'Goregaon', 19.1647, 72.8493),
    Station('malad', 'Malad', 19.1870, 72.8486),
    Station('kandivali', 'Kandivali', 19.2043, 72.8517),
    Station('borivali', 'Borivali', 19.2291, 72.8570),
    Station('dahisar', 'Dahisar', 19.2497, 72.8597),
    Station('mira-road', 'Mira Road', 19.2808, 72.8560),
    Station('vasai-road', 'Vasai Road', 19.3825, 72.8321),
    Station('virar', 'Virar', 19.4549, 72.8120),
    Station('csmt', 'CSMT', 18.9398, 72.8355),
    Station('masjid', 'Masjid', 18.9517, 72.8383),
    Station('byculla', 'Byculla', 18.9767, 72.8331),
    Station('matunga', 'Matunga', 19.0274, 72.8502),
    Station('sion', 'Sion', 19.0465, 72.8642),
    Station('kurla', 'Kurla', 19.0653, 72.8794),
    Station('ghatkopar', 'Ghatkopar', 19.0860, 72.9081),
    Station('vikhroli', 'Vikhroli', 19.1112, 72.9280),
    Station('kanjurmarg', 'Kanjurmarg', 19.1291, 72.9287),
    Station('bhandup', 'Bhandup', 19.1430, 72.9376),
    Station('mulund', 'Mulund', 19.1718, 72.9563),
    Station('thane', 'Thane', 19.1861, 72.9756),
    Station('dombivli', 'Dombivli', 19.2184, 73.0868),
    Station('kalyan', 'Kalyan', 19.2350, 73.1297),
    Station('badlapur', 'Badlapur', 19.1667, 73.2386),
    Station('karjat', 'Karjat', 18.9107, 73.3232),
    Station('lonavala', 'Lonavala', 18.7493, 73.4070),
    Station('wadala-road', 'Wadala Road', 19.0163, 72.8589),
    Station('chembur', 'Chembur', 19.0626, 72.9011),
    Station('mankhurd', 'Mankhurd', 19.0482, 72.9319),
    Station('vashi', 'Vashi', 19.0631, 72.9988),
    Station('nerul', 'Nerul', 19.0335, 73.0180),
    Station('cbd-belapur', 'CBD Belapur', 19.0189, 73.0390),
    Station('kharghar', 'Kharghar', 19.0263, 73.0595),
    Station('panvel', 'Panvel', 18.9894, 73.1214),
  ];

  static const List<TrainLine> lines = <TrainLine>[
    TrainLine('Western', <(String, int)>[
      ('churchgate', 0),
      ('marine-lines', 3),
      ('charni-road', 5),
      ('grant-road', 8),
      ('mumbai-central', 10),
      ('mahalaxmi', 14),
      ('lower-parel', 17),
      ('prabhadevi', 20),
      ('dadar', 22),
      ('mahim', 28),
      ('bandra', 32),
      ('khar-road', 35),
      ('santacruz', 37),
      ('vile-parle', 41),
      ('andheri', 45),
      ('jogeshwari', 49),
      ('goregaon', 53),
      ('malad', 57),
      ('kandivali', 61),
      ('borivali', 65),
      ('dahisar', 70),
      ('mira-road', 75),
      ('vasai-road', 90),
      ('virar', 102),
    ]),
    TrainLine('Central', <(String, int)>[
      ('csmt', 0),
      ('masjid', 3),
      ('byculla', 8),
      ('dadar', 18),
      ('matunga', 22),
      ('sion', 25),
      ('kurla', 29),
      ('ghatkopar', 36),
      ('vikhroli', 41),
      ('kanjurmarg', 44),
      ('bhandup', 47),
      ('mulund', 53),
      ('thane', 58),
      ('dombivli', 70),
      ('kalyan', 78),
      ('badlapur', 98),
      ('karjat', 130),
      ('lonavala', 180),
    ]),
    TrainLine('Harbour', <(String, int)>[
      ('csmt', 0),
      ('masjid', 3),
      ('wadala-road', 20),
      ('kurla', 32),
      ('chembur', 38),
      ('mankhurd', 46),
      ('vashi', 55),
      ('nerul', 63),
      ('cbd-belapur', 68),
      ('kharghar', 73),
      ('panvel', 84),
    ]),
    TrainLine('Harbour, Goregaon branch', <(String, int)>[
      ('wadala-road', 0),
      ('mahim', 12),
      ('bandra', 16),
      ('khar-road', 19),
      ('santacruz', 22),
      ('vile-parle', 26),
      ('andheri', 30),
      ('jogeshwari', 34),
      ('goregaon', 39),
    ]),
    TrainLine('Trans-Harbour', <(String, int)>[('thane', 0), ('vashi', 29), ('nerul', 37), ('panvel', 58)]),
  ];

  static Station? byId(String? id) {
    for (final s in stations) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Empty for cities without a station list yet.
  static List<Station> of(String citySlug) => citySlug == MumbaiTrains.citySlug ? stations : const <Station>[];
}
