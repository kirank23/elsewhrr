import 'package:experiences/app/app.dart';
import 'package:experiences/app/router.dart';
import 'package:experiences/core/clock.dart';
import 'package:experiences/data/mock/mock_backend.dart';
import 'package:experiences/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'test_backend.dart';

/// Pumps the whole app on a fresh seeded backend, optionally signed in.
class AppHarness {
  AppHarness._(this.tester, this.backend, this.router);

  final WidgetTester tester;
  final MockBackend backend;
  final GoRouter router;

  static Future<AppHarness> pump(WidgetTester tester, {String? userId, bool hostMode = false, Size? size, double textScale = 1}) async {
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
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutoRetry,
        overrides: [clockProvider.overrideWithValue(b.clock), mockBackendProvider.overrideWithValue(b)],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return const WandertureApp();
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    return AppHarness._(tester, b, router);
  }

  /// Goes to [location], lets data load, fails on any framework exception
  /// (overflows included). Returns where the router ended up.
  Future<String> visit(String location) async {
    router.go(location);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull, reason: location);
    return router.routerDelegate.currentConfiguration.uri.toString();
  }
}
