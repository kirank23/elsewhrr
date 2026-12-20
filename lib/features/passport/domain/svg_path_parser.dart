import 'dart:ui';

/// Parses the small part of SVG path data the city maps use: `M`, `L` and `Z`
/// with absolute coordinates. Every `M` starts a new sub-path, so an area can
/// have islands. Anything else is skipped, never thrown on.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'([A-Za-z])|(-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)').allMatches(data);
  String? command;
  double? x;
  var open = false;
  for (final t in tokens) {
    final letter = t.group(1);
    if (letter != null) {
      command = letter;
      x = null;
      if (letter == 'Z' && open) {
        path.close();
        open = false;
      }
      continue;
    }
    if (command != 'M' && command != 'L') continue;
    final n = double.parse(t.group(2)!);
    if (x == null) {
      x = n;
      continue;
    }
    if (command == 'M') {
      path.moveTo(x, n);
      open = true;
      // More pairs after an M are lines, as in SVG.
      command = 'L';
    } else if (open) {
      path.lineTo(x, n);
    }
    x = null;
  }
  return path;
}
