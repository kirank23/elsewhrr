import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/domain/hosts/onboarding_steps.dart';
import 'package:elsewhrr/features/discover/day_phrases.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  for (final width in const <double>[320, 360, 390]) {
    testWidgets('Small controls are at least 44 px tall to tap at $width', (tester) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                for (final size in AppButtonSize.values) AppButton(label: size.name, size: size, expand: false, onPressed: () => taps++),
                AppChip(label: 'chip', dense: true, onTap: () => taps++),
                SegmentedTabs<int>(tabs: const <(int, String)>[(0, 'one'), (1, 'two')], selected: 0, onChanged: (_) => taps++),
              ],
            ),
          ),
        ),
      );
      Future<void> check(String label, Finder box) async {
        final r = tester.getRect(box);
        expect(r.height, greaterThanOrEqualTo(43.99), reason: label);
        final before = taps;
        await tester.tapAt(Offset(r.center.dx, r.top + 0.5));
        await tester.tapAt(Offset(r.center.dx, r.bottom - 0.5));
        expect(taps, before + 2, reason: '$label edges');
      }

      for (final size in AppButtonSize.values) {
        await check(size.name, find.widgetWithText(AppButton, size.name));
      }
      await check('chip', find.byType(AppChip));
      await check('tab', find.ancestor(of: find.text('two'), matching: find.byType(GestureDetector)).first);
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('The nav is ink in host mode and white for guests', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi);
    await h.visit(Routes.host);
    await settle(tester);
    expect(tester.widget<FloatingPillNav>(find.byType(FloatingPillNav)).host, isTrue);
    await h.visit(Routes.explore);
    await settle(tester);
    expect(tester.widget<FloatingPillNav>(find.byType(FloatingPillNav)).host, isFalse);
  });

  testWidgets('Plan starts with only the weekend chosen, and still plans', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1400));
    await h.visit(Routes.plan);
    await settle(tester);
    bool chosen(String label) => tester
        .widgetList<AnimatedContainer>(find.ancestor(of: find.text(label), matching: find.byType(AnimatedContainer)))
        .any((c) => (c.decoration as BoxDecoration?)?.color == AppColors.sun);
    expect(chosen('This weekend'), isTrue);
    expect(chosen('Just me'), isFalse);
    expect(chosen('Adventurous'), isFalse);
    await tester.tap(find.text('Plan it'));
    await settle(tester);
    await settle(tester);
    expect(find.byWidgetPredicate((w) => w is Sticker && w.text == 'Plan 1'), findsOneWidget);
    expect(find.textContaining('going solo'), findsNothing);
    expect(find.textContaining('mood'), findsNothing);
  });

  testWidgets('Offline on Home: one strip, above everything', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    await settle(tester);
    expect(find.byType(OfflineBanner), findsNothing);
    h.backend.fault.update(h.backend.fault.settings.copyWith(offline: true));
    await settle(tester);
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(tester.getTopLeft(find.byType(OfflineBanner)).dy, lessThan(tester.getTopLeft(find.text('Mumbai').first).dy));
  });

  testWidgets('Next steps offers "Host tools" once live, not "While you wait"', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, size: const Size(390, 2000));
    final db = h.backend.db;
    final host = db.hosts.firstWhere((x) => x.userId == SeedIds.ravi)!;
    Future<void> show({required bool live}) async {
      db.hosts.put(host.copyWith(onboardingSteps: <String, bool>{for (final s in OnboardingSteps.all) s.$1: live}));
      await h.visit(Routes.hostNextSteps);
      await settle(tester);
    }

    await show(live: false);
    expect(find.text('While you wait'), findsOneWidget);
    await show(live: true);
    expect(find.text('Host tools'), findsOneWidget);
    expect(find.text('While you wait'), findsNothing);
  });

  testWidgets('Profile lists the wishlist once', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2600));
    await h.visit(Routes.profile);
    await settle(tester);
    expect(find.text('Wishlist'), findsOneWidget);
  });

  testWidgets('Help: popular questions have an icon for their topic', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2600));
    await h.visit(Routes.help);
    await settle(tester);
    expect(tester.widgetList<SettingsRow>(find.byType(SettingsRow)).map((r) => r.icon).toSet().length, greaterThan(3));
  });

  test('Home never hurries people', () {
    for (var d = 0; d < 7; d++) {
      for (var p = 0; p < 200; p++) {
        expect(DayPhrases.of(DateTime.utc(2026, 12, 14 + d), '$p').line, isNot(contains('go fast')));
      }
    }
  });
}
