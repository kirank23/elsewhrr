import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import 'account_social_test.dart' show accountLocations;
import 'customer_screens_test.dart' show customerLocations;
import 'host_admin_test.dart' show adminLocations, hostLocations;
import 'passport/passport_screens_test.dart' show passportLocations;

/// No button may sit under a notch or camera hole, or end a page behind the
/// phone's own navigation bar.
const Size _phone = Size(390, 844);
const EdgeInsets _insets = EdgeInsets.only(top: 59, bottom: 48);

/// Areas that react to a tap, on screen right now.
Iterable<(String, Rect)> _buttons(WidgetTester tester) sync* {
  for (final e in find.byType(RawGestureDetector).hitTestable().evaluate()) {
    final w = e.widget as RawGestureDetector;
    if (!w.gestures.containsKey(TapGestureRecognizer)) continue;
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    final r = box.localToGlobal(Offset.zero) & box.size;
    // A whole page or a photo that can be tapped may run to the edge.
    if (r.height > 200) continue;
    yield ('$r', r);
  }
}

/// Every page or list that scrolls up and down, on screen right now.
List<ScrollPosition> _vertical() => <ScrollPosition>[
  for (final e in find.byType(Scrollable).evaluate())
    if (((e as StatefulElement).state as ScrollableState).position case final p when p.axis == Axis.vertical && p.hasContentDimensions) p,
];

Future<void> _check(WidgetTester tester, String userId, List<String> Function(MockBackend) locations, {bool hostMode = false}) async {
  final h = await AppHarness.pump(tester, userId: userId, hostMode: hostMode, size: _phone, insets: _insets);
  final bad = <String>[];
  for (final l in locations(h.backend)) {
    await h.visit(l);
    // The same page can stay open between two links, still scrolled to its end.
    for (final p in _vertical()) {
      p.jumpTo(p.minScrollExtent);
    }
    await tester.pump(const Duration(milliseconds: 400));
    for (final (name, r) in _buttons(tester)) {
      if (r.top < _insets.top) bad.add('$l: under the notch $name');
    }
    // More than once: a long list only knows its real length once the end is
    // built, and the page title shrinks on the way down.
    for (var i = 0; i < 4; i++) {
      for (final p in _vertical()) {
        p.jumpTo(p.maxScrollExtent);
      }
      await tester.pump(const Duration(milliseconds: 400));
    }
    for (final (name, r) in _buttons(tester)) {
      if (r.bottom > _phone.height - _insets.bottom) bad.add('$l: behind the bottom bar $name');
    }
  }
  expect(bad, isEmpty, reason: bad.join('\n'));
}

void main() {
  testWidgets('customer screens clear the notch and the bottom bar', (t) => _check(t, SeedIds.rohan, customerLocations));
  testWidgets('account screens clear the notch and the bottom bar', (t) => _check(t, SeedIds.rohan, accountLocations));
  testWidgets('passport screens clear the notch and the bottom bar', (t) => _check(t, SeedIds.rohan, passportLocations));
  testWidgets('host screens clear the notch and the bottom bar', (t) => _check(t, SeedIds.ravi, hostLocations, hostMode: true));
  testWidgets('admin screens clear the notch and the bottom bar', (t) => _check(t, SeedIds.asha, adminLocations));
}
