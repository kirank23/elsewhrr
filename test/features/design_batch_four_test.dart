import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/features/host/maps_link.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  test('Passport offers no placeholder quests; areas without a real one are coming soon', () async {
    final (b, _, _) = await testBackend();
    final live = b.db.areaQuests.where((q) => q.isLive);
    expect(live, isNotEmpty);
    for (final q in live) {
      expect(q.title, isNot(contains('Sample')));
      expect(q.meta, isNot(contains('Mock')));
    }
    for (final a in b.db.areas.all) {
      if (b.areaIsOpen(a)) expect(live.where((q) => q.areaId == a.id), isNotEmpty, reason: a.slug);
    }
    expect(b.db.areas.where((a) => !b.areaIsOpen(a)), isNotEmpty);
  });

  for (final (name, user, host, route) in <(String, String, bool, String)>[
    ('a tab', SeedIds.rohan, false, Routes.explore),
    ('a pushed page', SeedIds.rohan, false, Routes.seeAll('forYou')),
  ]) {
    testWidgets('The nav hides on the way down and returns on the way up: $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: user, hostMode: host, size: const Size(390, 844));
      await h.visit(route);
      await settle(tester);
      final nav = find.byType(FloatingPillNav);
      expect(nav.hitTestable(), findsOneWidget);
      await tester.dragFrom(const Offset(195, 600), const Offset(0, -300));
      await settle(tester);
      expect(nav.hitTestable(), findsNothing);
      expect(tester.getTopLeft(nav).dy, greaterThanOrEqualTo(844));
      await tester.dragFrom(const Offset(195, 400), const Offset(0, 80));
      await settle(tester);
      expect(nav.hitTestable(), findsOneWidget);
    });
  }

  testWidgets('The nav stays put for screen readers', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    await settle(tester);
    await tester.dragFrom(const Offset(195, 600), const Offset(0, -300));
    await settle(tester);
    expect(find.byType(FloatingPillNav).hitTestable(), findsOneWidget);
  });

  testWidgets('Loading shapes fit small screens, large text and unbounded pages', (tester) async {
    for (final (size, scale) in const <(Size, double)>[(Size(320, 480), 1.3), (Size(390, 844), 1), (Size(820, 1180), 1)]) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      for (final w in <Widget>[
        const SkeletonPhotoRows(photo: 148),
        const SkeletonCards(imageHeight: 252),
        SkeletonGrid(columnsFor: (w) => w > 600 ? 3 : 2),
        const SingleChildScrollView(child: SkeletonCards(imageHeight: 252)),
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
            child: MaterialApp(home: Scaffold(body: w)),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: '$w at $size');
      }
    }
    addTearDown(tester.view.reset);
  });

  testWidgets('A photo label shrinks instead of cutting the time', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          home: Center(child: SizedBox(width: 60, child: PhotoTag('Fri · 11 am'))),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.text('Fri · 11 am')).overflow, isNull);
    expect(tester.getRect(find.text('Fri · 11 am')).width, lessThanOrEqualTo(40.01));
  });

  test('Captions are at least 12 px', () {
    for (final s in <TextStyle>[AppText.caption, AppText.priceStrike, AppText.small]) {
      expect(s.fontSize, greaterThanOrEqualTo(12));
    }
  });

  test('Short Maps links: found in shared text, and only Google is ever opened', () {
    expect(MapsLink.shortIn('Worli Fort https://maps.app.goo.gl/AbC-123?g_st=ic'), Uri.parse('https://maps.app.goo.gl/AbC-123'));
    expect(MapsLink.shortIn('goo.gl/maps/xyz'), Uri.parse('https://goo.gl/maps/xyz'));
    expect(MapsLink.shortIn('https://evil.example/maps'), isNull);
    expect(MapsLink.isGoogle(Uri.parse('https://www.google.com/maps/place/x')), isTrue);
    expect(MapsLink.isGoogle(Uri.parse('https://google.com.evil.example/maps')), isFalse);
    expect(MapsLink.isGoogle(Uri.parse('http://www.google.com/maps')), isFalse);
  });

  testWidgets('A host can paste a shared Maps link for the exact spot', (tester) async {
    var links = <String>[];
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 2400), openShortLink: (_) async => links);
    await h.visit(Routes.editListing(SeedIds.experience('koli-village-sunrise-walk'), step: 1));
    await settle(tester);
    await tester.tap(find.text('Change'));
    await settle(tester);
    await tester.tap(find.text('Set it again'));
    await settle(tester);
    final field = find.descendant(
      of: find.ancestor(of: find.text('Paste the link or numbers'), matching: find.byType(AppTextField)),
      matching: find.byType(TextField),
    );
    Future<void> paste() async {
      await tester.enterText(field, 'https://maps.app.goo.gl/abc123');
      await tester.pump();
      await tester.tap(find.text('Use this spot'));
      await settle(tester);
    }

    await paste();
    expect(find.textContaining('doesn’t say where the pin is'), findsOneWidget);
    links = <String>['https://www.google.com/maps/place/Worli/@19.5,72.1,17z/data=!3m1!8m2!3d19.02371!4d72.81654'];
    await paste();
    expect(find.text('Check on Google Maps'), findsOneWidget);
  });
}
