import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/safety_states.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('Search finds an activity by name, and its results keep the words', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2400));
    await h.visit(Routes.search());
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'pottery');
    await settle(tester);
    expect(find.text('Pottery wheel in Bandra'), findsOneWidget);
    // Straight to Search, without tapping a suggestion.
    await tester.tap(find.text('Search').last);
    await settle(tester);
    expect(h.router.state.uri.path, Routes.searchResultsPath);
    expect(h.router.state.uri.queryParameters['q'], 'pottery');
    expect(find.text('“pottery” in Mumbai'), findsOneWidget);
    expect(find.text('Koli village sunrise walk'), findsNothing);
  });

  testWidgets('Search finds a host, a place, and says so when nothing matches', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2400));
    final koli = h.backend.db.experiences.require(SeedIds.experience('koli-village-sunrise-walk'));
    final host = h.backend.db.hosts.require(koli.hostId).displayName;
    await h.visit(Routes.search());
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, host);
    await settle(tester);
    expect(find.text('Host'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'bandra');
    await settle(tester);
    expect(find.text('Neighbourhood in Mumbai'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await settle(tester);
    expect(find.textContaining('Nothing matches “zzzz”'), findsOneWidget);
  });

  testWidgets('Search never gives away where the mystery meets or who hosts it', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    final db = h.backend.db;
    final m = db.experiences.firstWhere((e) => e.isMystery)!;
    for (final words in <String>[db.hosts.require(m.hostId).displayName, if (m.neighbourhoodId != null) db.neighbourhoods.require(m.neighbourhoodId!).name]) {
      if (m.title.toLowerCase().contains(words.toLowerCase()) || m.summary.toLowerCase().contains(words.toLowerCase())) continue;
      final r = await tester.runAsync(
        () =>
            ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
                .read(experienceRepositoryProvider)
                .search(ExperienceQuery(cityId: m.cityId, text: words)),
      );
      expect(r!.valueOrNull!.where((c) => c.experience.isMystery), isEmpty, reason: words);
    }
  });

  testWidgets('Review bars only show when they add up to the total', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
    final db = h.backend.db;
    final e = db.experiences.require(SeedIds.experience('koli-village-sunrise-walk'));
    final written = db.reviews.where((r) => r.experienceId == e.id).length;
    expect(written, lessThan(e.ratingCount));
    await h.visit(Routes.experienceReviews(e.slug));
    await settle(tester);
    expect(find.byType(ProgressBar), findsNothing);
    expect(find.textContaining('The latest $written reviews are below'), findsOneWidget);
    db.experiences.put(e.copyWith(ratingCount: written));
    await h.visit(Routes.explore);
    await h.visit(Routes.experienceReviews(e.slug));
    await settle(tester);
    expect(find.byType(ProgressBar), findsNWidgets(5));
  });

  for (final size in const <Size>[Size(360, 740), Size(390, 844)]) {
    testWidgets('Welcome shows Explore and Get started without scrolling at $size', (tester) async {
      await AppHarness.pump(tester, size: size);
      await settle(tester);
      expect(tester.getRect(find.text('Explore')).bottom, lessThan(size.height));
      expect(tester.getRect(find.text('Get started')).bottom, lessThan(size.height));
      expect(tester.getTopLeft(find.text('Become a host')).dy, greaterThan(tester.getTopLeft(find.text('Get started')).dy));
    });
  }

  for (final status in <BookingStatus>[BookingStatus.confirmed, BookingStatus.awaitingFriends, BookingStatus.pendingPayment, BookingStatus.expired]) {
    testWidgets('Trip day shows a QR ticket only when confirmed: ${status.name}', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
      final db = h.backend.db;
      SafetyStates(h.backend);
      final b = db.bookings.firstWhere((b) => b.code == SafetyStates.code)!;
      db.bookings.put(b.copyWith(status: status));
      await h.visit(Routes.tripDay(b.code));
      await settle(tester);
      expect(find.byType(QrCard), status == BookingStatus.confirmed ? findsOneWidget : findsNothing);
      if (status == BookingStatus.awaitingFriends || status == BookingStatus.pendingPayment) expect(find.text('Not confirmed yet'), findsOneWidget);
    });
  }

  testWidgets('Confirmation opens the ticket in one tap', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1800));
    SafetyStates(h.backend);
    final b = h.backend.db.bookings.firstWhere((b) => b.code == SafetyStates.code)!;
    await h.visit(Routes.bookingConfirmed(b.code));
    await settle(tester);
    await tester.tap(find.text('Show my ticket'));
    await settle(tester);
    expect(h.router.state.uri.path, Routes.tripDay(b.code));
    expect(find.byType(QrCard), findsOneWidget);
  });

  test('Every tag colour has readable text (WCAG AA)', () {
    for (final c in <Color>[
      AppColors.sun,
      AppColors.sky,
      AppColors.coral,
      AppColors.green,
      AppColors.greenLight,
      AppColors.violet,
      AppColors.violetLight,
      AppColors.danger,
      AppColors.dangerLight,
      AppColors.ink,
      AppColors.royal,
    ]) {
      final a = c.computeLuminance() + 0.05;
      final b = AppColors.onTag(c).computeLuminance() + 0.05;
      expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5), reason: '$c');
    }
  });
}
