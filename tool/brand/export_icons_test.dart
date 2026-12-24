// Exports the PNGs flutter_launcher_icons needs from the logo SVGs.
//
//   flutter test tool/brand/export_icons_test.dart
//   dart run flutter_launcher_icons
//
// Writes into assets/brand/icon/ (not bundled with the app):
// - app-icon-1024.png: elsewhrr-app-icon.svg as it is, sky background.
// - app-icon-foreground-1024.png: the same ticket on a clear background,
//   shrunk so it fits inside Android's adaptive-icon safe circle (66 of
//   108 dp), whatever mask the phone uses.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const int _size = 1024;

/// The ticket's rounded corners must stay inside the circle of diameter
/// 66/108 of the icon; the ticket's diagonal is about 0.98 of the icon.
const double _foregroundScale = 0.62;

Future<void> _export(String svg, String out) async {
  final info = await vg.loadPicture(SvgStringLoader(svg), null);
  final image = await info.picture.toImage(_size, _size);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  info.picture.dispose();
  image.dispose();
  File(out)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test('export app icon PNGs', () async {
    final svg = File('assets/brand/elsewhrr-app-icon.svg').readAsStringSync();
    final background = RegExp(r'<rect width="1024" height="1024" fill="#A9D4FF"/>');
    expect(background.hasMatch(svg), isTrue, reason: 'the icon file changed; check the background rect');

    const offset = _size * (1 - _foregroundScale) / 2;
    final foreground = svg.replaceFirst(background, '<g transform="translate($offset $offset) scale($_foregroundScale)">').replaceFirst('</svg>', '</g></svg>');

    await _export(svg, 'assets/brand/icon/app-icon-1024.png');
    await _export(foreground, 'assets/brand/icon/app-icon-foreground-1024.png');
  });
}
