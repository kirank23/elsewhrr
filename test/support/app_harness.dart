import 'dart:io';

import 'package:elsewhrr/app/app.dart';
import 'package:elsewhrr/app/router.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/features/common/travel.dart';
import 'package:elsewhrr/features/discover/home_screen.dart';
import 'package:elsewhrr/features/host/maps_link.dart';
import 'package:elsewhrr/features/passport/data/device_check_in.dart';
import 'package:elsewhrr/features/passport/passport_providers.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'test_backend.dart';

/// Decodes the 3D emoji up front: in tests, images otherwise stay blank until
/// real time passes.
Future<void> precacheEmoji(WidgetTester tester) async {
  final context = tester.element(find.byType(ElsewhrrApp));
  await tester.runAsync(() async {
    final files = Directory('assets/emoji').listSync().whereType<File>().where((f) => f.path.endsWith('.png'));
    await Future.wait(<Future<void>>[for (final f in files) precacheImage(AssetImage('assets/emoji/${f.uri.pathSegments.last}'), context)]);
  });
}

/// Finds a page or celebration title, with or without a highlighted word.
Finder findHeadline(String text) => find.byElementPredicate((e) {
  final w = e.widget;
  if (w is HighlightText) return w.text == text;
  return w is Text && w.data == text && (w.style == AppText.h1 || w.style == AppText.h3) && e.findAncestorWidgetOfExactType<HighlightText>() == null;
}, description: 'headline "$text"');

/// Pumps the whole app on a fresh seeded backend, optionally signed in.
class AppHarness {
  AppHarness._(this.tester, this.backend, this.router);

  final WidgetTester tester;
  final MockBackend backend;
  final GoRouter router;

  static Future<AppHarness> pump(
    WidgetTester tester, {
    String? userId,
    bool hostMode = false,
    Size? size,
    double textScale = 1,
    EdgeInsets insets = EdgeInsets.zero,
    bool distances = false,
    CheckInDevice? device,
    OpenShortLink? openShortLink,
    List<Override> overrides = const <Override>[],
  }) async {
    late MockBackend b;
    await tester.runAsync(() async {
      final (backend, _, _) = await testBackend();
      b = backend;
      if (userId != null) await signIn(b, userId, hostMode: hostMode);
    });
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    if (insets != EdgeInsets.zero) {
      // A notch, a camera hole and the phone's own navigation bar.
      final p = FakeViewPadding(left: insets.left, top: insets.top, right: insets.right, bottom: insets.bottom);
      tester.view.padding = p;
      tester.view.viewPadding = p;
    }
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutoRetry,
        overrides: [
          clockProvider.overrideWithValue(b.clock),
          visitorSeedProvider.overrideWithValue('visitor'),
          mockBackendProvider.overrideWithValue(b),
          if (device != null) checkInDeviceProvider.overrideWithValue(device),
          ...overrides,
          if (openShortLink != null) openShortLinkProvider.overrideWithValue(openShortLink),
          if (distances) distancesEnabledProvider.overrideWithValue(true),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return const ElsewhrrApp();
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await precacheEmoji(tester);
    return AppHarness._(tester, b, router);
  }

  /// Goes to [location], lets data load, fails on any framework exception
  /// (overflows included). Returns where the router ended up.
  Future<String> visit(String location) async {
    router.go(location);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    final error = tester.takeException();
    final detail = error is FlutterError ? error.toStringDeep() : '$error';
    expect(error, isNull, reason: '$location\n$detail');
    return router.routerDelegate.currentConfiguration.uri.toString();
  }
}
