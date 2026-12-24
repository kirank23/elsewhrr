import 'dart:math' as math;
import 'dart:ui';

import 'svg_path_parser.dart';

/// Converts a place on Earth to map units.
class MapProjection {
  const MapProjection({required this.minLng, required this.maxLat, required this.cosLat, required this.scale, required this.offsetX, required this.pad});

  factory MapProjection.fromJson(Map<String, dynamic> j) {
    double n(String k) => (j[k] as num).toDouble();
    return MapProjection(minLng: n('min_lng'), maxLat: n('max_lat'), cosLat: n('cos_lat'), scale: n('scale'), offsetX: n('offset_x'), pad: n('pad'));
  }

  final double minLng;
  final double maxLat;
  final double cosLat;
  final double scale;
  final double offsetX;
  final double pad;

  Offset toMap(double lat, double lng) => Offset(offsetX + (lng - minLng) * cosLat * scale, pad + (maxLat - lat) * scale);
}

class MapArea {
  const MapArea({required this.id, required this.name, required this.shortName, required this.path, required this.label, required this.bounds});

  factory MapArea.fromJson(Map<String, dynamic> j) {
    final l = _numbers(j['label']);
    final b = _numbers(j['bounds']);
    return MapArea(
      id: j['id'] as String,
      name: j['name'] as String,
      shortName: j['short_name'] as String,
      path: parseSvgPath(j['path'] as String),
      label: Offset(l[0], l[1]),
      bounds: Rect.fromLTRB(b[0], b[1], b[2], b[3]),
    );
  }

  /// An area added by an admin, which the map file has no shape for: a circle
  /// around its middle.
  factory MapArea.round({required String id, required String name, required String shortName, required Offset at}) {
    final r = Rect.fromCircle(center: at, radius: 13);
    return MapArea(id: id, name: name, shortName: shortName, path: Path()..addOval(r), label: at, bounds: r);
  }

  /// Stable id, the area's slug in the database.
  final String id;
  final String name;
  final String shortName;

  /// In map units, parsed once when the map loads.
  final Path path;
  final Offset label;
  final Rect bounds;
}

class WaterLabel {
  const WaterLabel({required this.text, required this.at, required this.vertical});

  final String text;
  final Offset at;
  final bool vertical;
}

/// A city's shape, split into areas.
class CityMap {
  CityMap({
    required this.cityId,
    required this.cityName,
    required this.size,
    required this.projection,
    required this.attribution,
    this.licenseUrl,
    required this.outline,
    required this.areas,
    required this.waterLabels,
  });

  factory CityMap.fromJson(Map<String, dynamic> j) {
    final box = _numbers(j['view_box']);
    return CityMap(
      cityId: j['city_id'] as String,
      cityName: j['city_name'] as String,
      size: Size(box[0], box[1]),
      projection: MapProjection.fromJson(j['projection'] as Map<String, dynamic>),
      attribution: j['attribution'] as String,
      licenseUrl: (j['license'] as Map<String, dynamic>?)?['url'] as String?,
      outline: parseSvgPath(j['outline'] as String),
      areas: <MapArea>[for (final a in j['areas'] as List<dynamic>) MapArea.fromJson(a as Map<String, dynamic>)],
      waterLabels: <WaterLabel>[
        for (final w in (j['water_labels'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<String, dynamic>>())
          WaterLabel(text: w['text'] as String, at: Offset(_numbers(w['at'])[0], _numbers(w['at'])[1]), vertical: w['vertical'] as bool? ?? false),
      ],
    );
  }

  /// The same map with more areas on top.
  CityMap plus(Iterable<MapArea> more) => CityMap(
    cityId: cityId,
    cityName: cityName,
    size: size,
    projection: projection,
    attribution: attribution,
    licenseUrl: licenseUrl,
    outline: outline,
    areas: <MapArea>[...areas, ...more],
    waterLabels: waterLabels,
  );

  /// Whether a place on Earth falls on this map.
  bool covers(double lat, double lng) => (Offset.zero & size).contains(projection.toMap(lat, lng));

  final String cityId;
  final String cityName;
  final Size size;
  final MapProjection projection;
  final String attribution;

  /// Where the licence of the shapes can be read.
  final String? licenseUrl;
  final Path outline;
  final List<MapArea> areas;
  final List<WaterLabel> waterLabels;

  late final Map<String, MapArea> _byId = <String, MapArea>{for (final a in areas) a.id: a};

  MapArea? area(String id) => _byId[id];

  /// The area under [point] (map units). When nothing is hit, the nearest area
  /// whose label is within [slop] map units, which helps with the tiny ones.
  MapArea? hitTest(Offset point, {double slop = 0}) {
    for (final a in areas.reversed) {
      if (a.path.contains(point)) return a;
    }
    MapArea? best;
    var distance = slop;
    for (final a in areas) {
      final d = (a.label - point).distance;
      if (d <= distance && slop > 0) {
        best = a;
        distance = d;
      }
    }
    return best;
  }
}

/// Where the map sits in its card, and the camera for a chosen area. All
/// camera values are for a child that fills the card, as in InteractiveViewer.
class MapCamera {
  MapCamera({required this.viewport, required this.map, this.padding = 8})
    : fit = math.max(0.01, math.min((viewport.width - padding * 2) / map.width, (viewport.height - padding * 2) / map.height)) {
    origin = Offset((viewport.width - map.width * fit) / 2, (viewport.height - map.height * fit) / 2);
  }

  static const double maxAreaZoom = 3.2;
  // Far enough that quests a kilometre apart come apart on a small phone.
  static const double maxZoom = 6;

  final Size viewport;
  final Size map;
  final double padding;

  /// Screen pixels per map unit at zoom 1.
  final double fit;
  late final Offset origin;

  Offset toScene(Offset point) => origin + point * fit;
  Offset toMap(Offset scene) => (scene - origin) / fit;
  Rect rectToScene(Rect r) => Rect.fromPoints(toScene(r.topLeft), toScene(r.bottomRight));

  /// Zoom and shift that show all of [bounds] in the card, above [covered]
  /// pixels hidden by the sheet. Screen = scene * zoom + shift.
  ({double zoom, Offset shift}) focus(Rect bounds, {double covered = 0}) {
    const side = 45.0;
    const vertical = 35.0;
    final r = rectToScene(bounds);
    final height = math.max(1, viewport.height - covered);
    final roomX = math.max(1, viewport.width - side * 2);
    final roomY = math.max(1, height - vertical * 2);
    final zoom = math.min(maxAreaZoom, math.min(roomX / r.width, roomY / r.height)).toDouble().clamp(1.0, maxAreaZoom);
    return (zoom: zoom, shift: Offset(viewport.width / 2, height / 2) - r.center * zoom);
  }
}

/// Pins drawn as one because they would overlap on screen.
class PinCluster<T> {
  PinCluster(this.items, this.at);

  final List<T> items;
  final Offset at;

  /// Joins pins closer than [distance] pixels. [items] are in screen space.
  static List<PinCluster<T>> group<T>(List<(T, Offset)> items, {double distance = 36}) {
    final out = <PinCluster<T>>[];
    for (final (item, at) in items) {
      final i = out.indexWhere((c) => (c.at - at).distance < distance);
      if (i < 0) {
        out.add(PinCluster<T>(<T>[item], at));
        continue;
      }
      final c = out[i];
      final n = c.items.length;
      out[i] = PinCluster<T>(<T>[...c.items, item], (c.at * n.toDouble() + at) / (n + 1));
    }
    return out;
  }
}

List<double> _numbers(Object? v) => <double>[for (final n in v! as List<dynamic>) (n as num).toDouble()];
