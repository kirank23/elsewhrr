import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/travel/stations.dart';
import '../../domain/travel/travel_time.dart';
import '../../theme/theme.dart';

/// Where to meet, next to the closest station. Drawn on the phone from the
/// station list, to scale: it shows no streets, so "Open maps" sits beside it.
class MeetingMap extends StatelessWidget {
  const MeetingMap({super.key, required this.lat, required this.lng, required this.station, required this.stationKm});

  final double lat;
  final double lng;
  final Station station;
  final double stationKm;

  static const double height = 150;

  /// "5 min walk from Mahim station".
  static String caption(Station s, double lat, double lng, double km) {
    final t = TravelTime.estimate((s.lat, s.lng), lat, lng);
    return t.mode == TravelMode.walk ? 'About ${t.duration} walk from ${s.name} station' : 'About ${km.toStringAsFixed(1)} km from ${s.name} station';
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRect(
        child: CustomPaint(
          size: const Size(double.infinity, height),
          painter: _MapPainter(lat: lat, lng: lng, station: station, stationKm: stationKm, textScaler: MediaQuery.textScalerOf(context)),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.lat, required this.lng, required this.station, required this.stationKm, required this.textScaler});

  final double lat;
  final double lng;
  final Station station;
  final double stationKm;
  final TextScaler textScaler;

  static const double _kmPerDegree = 111.2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = AppColors.mapLand);

    // The place and the station share the middle of the picture.
    final midLat = (lat + station.lat) / 2;
    final midLng = (lng + station.lng) / 2;
    final kmPerLng = _kmPerDegree * math.cos(midLat * math.pi / 180);
    final dx = (lng - station.lng).abs() * kmPerLng;
    final dy = (lat - station.lat).abs() * _kmPerDegree;
    // Room for a name on each side.
    final across = math.max(40.0, size.width - 2 * (math.max(_name('Meet here', size).width, _name(station.name, size).width) + 26));
    final scale = <double>[across / math.max(dx, 0.01), size.height * 0.4 / math.max(dy, 0.01), size.height / 0.6].reduce(math.min);
    Offset at(double la, double ln) => Offset(size.width / 2 + (ln - midLng) * kmPerLng * scale, size.height / 2 - (la - midLat) * _kmPerDegree * scale);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = AppColors.line;
    for (final line in MumbaiTrains.lines) {
      final path = Path();
      for (final (i, (id, _)) in line.stops.indexed) {
        final s = MumbaiTrains.byId(id)!;
        final o = at(s.lat, s.lng);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, track);
    }
    final pin = at(lat, lng);
    final stop = at(station.lat, station.lng);
    _dots(canvas, stop, pin);

    final ink = Paint()..color = AppColors.ink;
    for (final s in MumbaiTrains.stations) {
      final o = at(s.lat, s.lng);
      if (s.id != station.id && (Offset.zero & size).contains(o)) canvas.drawCircle(o, 4, Paint()..color = AppColors.muted);
    }
    canvas
      ..drawCircle(stop, 8, ink)
      ..drawCircle(stop, 4, Paint()..color = AppColors.surface);

    final tip = pin;
    final head = tip - const Offset(0, 20);
    canvas
      ..drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(tip.dx - 9, head.dy + 5)
          ..lineTo(tip.dx + 9, head.dy + 5)
          ..close(),
        ink,
      )
      ..drawCircle(head, 12, ink)
      ..drawCircle(head, 5, Paint()..color = AppColors.sun);

    // Names go on the outer side, so they never cross the dotted line.
    final pinRight = pin.dx >= stop.dx;
    _label(canvas, size, 'Meet here', head, right: pinRight, gap: 16);
    _label(canvas, size, station.name, stop, right: !pinRight, gap: 13);
  }

  void _dots(Canvas canvas, Offset a, Offset b) {
    final length = (b - a).distance;
    final paint = Paint()..color = AppColors.royal;
    for (var d = 14.0; d < length; d += 9) {
      canvas.drawCircle(Offset.lerp(a, b, d / length)!, 2.2, paint);
    }
  }

  TextPainter _name(String text, Size size) => TextPainter(
    text: TextSpan(
      text: text,
      style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: size.width * 0.36);

  void _label(Canvas canvas, Size size, String text, Offset at, {required bool right, required double gap}) {
    final tp = _name(text, size);
    final x = right ? at.dx + gap : at.dx - gap - tp.width;
    final o = Offset(x.clamp(6, math.max(6, size.width - tp.width - 6)), (at.dy - tp.height / 2).clamp(4, math.max(4, size.height - tp.height - 4)));
    canvas.drawRRect(RRect.fromRectAndRadius((o & tp.size).inflate(3), const Radius.circular(6)), Paint()..color = AppColors.mapLand.withValues(alpha: 0.9));
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.lat != lat || old.lng != lng || old.station.id != station.id || old.textScaler != textScaler;
}
