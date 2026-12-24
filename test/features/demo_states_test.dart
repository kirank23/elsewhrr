import 'package:elsewhrr/app/app.dart';
import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/features/demo/demo_controls_screen.dart';
import 'package:elsewhrr/features/discover/experience_details_screen.dart';
import 'package:elsewhrr/features/states/force_update_screen.dart';
import 'package:elsewhrr/features/states/maintenance_screen.dart';
import 'package:elsewhrr/features/states/not_found_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Milestone 7: demo controls, takeover state screens and deep links.
void main() {
  const phone = Size(320, 640);

  Future<void> settle(WidgetTester tester, [int ms = 500]) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  DemoRepository demoOf(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(ElsewhrrApp))).read(demoRepositoryProvider);

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('Demo controls render signed out and signed in at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, size: phone, textScale: 1.3);
    expect(await h.visit(Routes.demo), Routes.demo);
    expect(find.byType(DemoControlsScreen), findsOneWidget);
    expect(find.text('Sign in (or switch user) to trigger events.'), findsOneWidget);
    final h2 = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    await h2.visit(Routes.demo);
    expect(find.text('Host checks Rohan in'), findsOneWidget);
  });

  testWidgets('Switch user → Ravi lands on the host Today screen', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.demo);
    await tapText(tester, 'Ravi Tandel');
    await settle(tester);
    expect(h.router.routerDelegate.currentConfiguration.uri.path, Routes.host);
    expect(find.text('Today'), findsWidgets);
  });

  testWidgets('Time travel +1 day moves the demo clock', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final before = h.backend.clock.now();
    await h.visit(Routes.demo);
    await tapText(tester, '+1 day');
    expect(h.backend.clock.now().difference(before).inHours, greaterThanOrEqualTo(24));
    // Travelling runs the background tick (holds expire, refunds process later).
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Demo script opens from Demo controls', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.demo);
    await tester.runAsync(() async {
      await tester.tap(find.text('Open the 7-minute demo script'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(tester);
    expect(find.textContaining('A customer books a split-pay deal'), findsOneWidget);
  });

  testWidgets('Maintenance takes over every route and Try again returns when it ends', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    final demo = demoOf(tester);
    await tester.runAsync(() => demo.setFaults(demo.faults.copyWith(maintenance: true)));
    expect(await h.visit(Routes.trips), Routes.maintenance);
    expect(find.byType(MaintenanceScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Try again'));
    await tester.pump();
    await tester.runAsync(() => demo.setFaults(demo.faults.copyWith(maintenance: false)));
    await tester.tap(find.text('Try again'));
    await settle(tester, 800);
    expect(h.router.routerDelegate.currentConfiguration.uri.path, isNot(Routes.maintenance));
  });

  testWidgets('Force update: Update now clears the flag and returns to the app', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    final demo = demoOf(tester);
    await tester.runAsync(() => demo.setFaults(demo.faults.copyWith(forceUpdate: true)));
    expect(await h.visit(Routes.explore), Routes.forceUpdate);
    expect(find.byType(ForceUpdateScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Update now'));
    await tester.pump();
    await tester.tap(find.text('Update now'));
    await tester.pump(const Duration(milliseconds: 1600));
    await settle(tester);
    expect(demo.faults.forceUpdate, isFalse);
    expect(h.router.routerDelegate.currentConfiguration.uri.path, Routes.explore);
  });

  testWidgets('Unknown routes show the friendly not-found screen', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    await h.visit('/no/such/place');
    expect(find.byType(NotFoundScreen), findsOneWidget);
    await tapText(tester, 'Back to Explore');
    expect(h.router.routerDelegate.currentConfiguration.uri.path, Routes.explore);
  });

  testWidgets('Deep links open the right screen', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    expect(await h.visit('elsewhrr://experience/koli-village-sunrise-walk'), '/experience/koli-village-sunrise-walk');
    expect(find.byType(ExperienceDetailsScreen), findsOneWidget);
    expect(await h.visit('https://elsewhrr.com/explore'), Routes.explore);
  });

  test('Routes.fromDeepLink maps app and web links', () {
    expect(Routes.fromDeepLink('elsewhrr://experience/koli-village-sunrise-walk'), '/experience/koli-village-sunrise-walk');
    expect(Routes.fromDeepLink('elsewhrr://booking/EL-ABC123'), '/booking/EL-ABC123');
    expect(Routes.fromDeepLink('https://elsewhrr.com/pay/tok123'), '/pay/tok123');
    expect(Routes.fromDeepLink('https://elsewhrr.com/search?q=trek'), '/search?q=trek');
    expect(Routes.fromDeepLink('passport'), '/passport');
  });

  testWidgets('Offline mode keeps cached data on screen with a banner', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.explore);
    final demo = demoOf(tester);
    await tester.runAsync(() => demo.setFaults(demo.faults.copyWith(offline: true)));
    await settle(tester);
    expect(find.byType(OfflineBanner), findsWidgets);
    expect(find.byType(ErrorState), findsNothing);
    await tester.runAsync(() => demo.setFaults(const FaultSettings(latency: LatencyMode.off)));
  });
}
