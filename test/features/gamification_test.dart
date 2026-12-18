import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/features/passport/badge_celebration_screen.dart';
import 'package:elsewhrr/features/passport/passport_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

/// Milestone 5: passport, games and check-in effects.
List<String> passportLocations(MockBackend b) {
  final db = b.db;
  final rohan = SeedIds.rohan;
  final quests = db.quests.all.toList();
  final triviaExp = db.triviaQuestions.all.map((q) => q.experienceId).toSet();
  final triviaBooking = db.bookings.firstWhere((x) => x.userId == rohan && x.status == BookingStatus.completed && triviaExp.contains(x.experienceId));
  final earned = db.userBadges.firstWhere((u) => u.userId == rohan);
  return <String>[
    Routes.passport,
    Routes.levels,
    Routes.neighbourhoodMap,
    Routes.guessThePlace,
    Routes.storyCards,
    for (final q in quests) Routes.quest(q.id),
    if (triviaBooking != null) Routes.trivia(triviaBooking.code),
    if (earned != null) Routes.celebration(earned.badgeId),
    Routes.celebration('missing-badge'),
  ];
}

void main() {
  const phone = Size(320, 640);

  Future<void> settle(WidgetTester tester, [int ms = 500]) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  testWidgets('Rohan: every passport and game screen at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    for (final l in passportLocations(h.backend)) {
      await h.visit(l);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull, reason: l);
      expect(find.byType(ErrorState), findsNothing, reason: 'no error state on $l');
    }
  });

  testWidgets('Tablet and reduce-motion: passport grid and celebration', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(1024, 768));
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final earned = h.backend.db.userBadges.firstWhere((u) => u.userId == SeedIds.rohan)!;
    for (final l in <String>[Routes.passport, Routes.neighbourhoodMap, Routes.storyCards, Routes.levels, Routes.celebration(earned.badgeId)]) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
  });

  testWidgets('Kabir (new user): empty passport states', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: phone, textScale: 1.3);
    for (final l in <String>[Routes.passport, Routes.levels, Routes.storyCards, Routes.neighbourhoodMap, Routes.guessThePlace]) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
  });

  testWidgets('Monsoon Trail shows 2 of 4 on the quest screen', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final monsoon = h.backend.db.quests.firstWhere((q) => q.name == 'Mumbai Monsoon Trail')!;
    await h.visit(Routes.quest(monsoon.id));
    expect(find.text('2 of 4 done'), findsOneWidget);
    expect(find.textContaining('MONSOON20'), findsOneWidget);
  });

  testWidgets('A newly earned badge opens the celebration once, then never again', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final db = h.backend.db;
    await h.visit(Routes.trips);
    final badge = db.badges.all.firstWhere((b) => db.userBadges.get('${SeedIds.rohan}|${b.id}') == null && !b.isHidden);
    db.userBadges.put(UserBadge(userId: SeedIds.rohan, badgeId: badge.id, earnedAt: h.backend.now));
    await settle(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(BadgeCelebrationScreen), findsOneWidget);
    expect(find.text(badge.name), findsWidgets);
    expect(db.userBadges.require('${SeedIds.rohan}|${badge.id}').seenCelebration, isTrue);

    await tester.tap(find.text('Keep exploring'));
    await settle(tester);
    expect(find.byType(BadgeCelebrationScreen), findsNothing);
    await h.visit(Routes.explore);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BadgeCelebrationScreen), findsNothing);
  });

  testWidgets('Host checks Rohan in (demo): XP, quest progress and Passport update', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final db = h.backend.db;
    final xpBefore = db.profiles.require(SeedIds.rohan).xp;
    await h.visit(Routes.passport);
    final container = ProviderScope.containerOf(tester.element(find.byType(PassportScreen)));
    late AppResult<String> r;
    await tester.runAsync(() async {
      final demo = container.read(demoRepositoryProvider);
      if (h.backend.db.bookings.where((b) => b.userId == SeedIds.rohan && b.status == BookingStatus.confirmed).isEmpty) {
        await demo.trigger(DemoEvent.allFriendsPay);
      }
      r = await demo.trigger(DemoEvent.hostChecksInRohan);
    });
    await settle(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(r.failureOrNull, isNull, reason: r.failureOrNull?.message);
    expect(db.profiles.require(SeedIds.rohan).xp, greaterThanOrEqualTo(xpBefore + 100));
    if (find.byType(BadgeCelebrationScreen).evaluate().isNotEmpty) {
      await tester.tap(find.text('Keep exploring'));
      await settle(tester);
    }
    await h.visit(Routes.passport);
    expect(find.byType(ErrorState), findsNothing);
  });

  testWidgets('Trip trivia: answering shows the explanation and awards XP for correct answers', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    turnOnGames(h.backend);
    final db = h.backend.db;
    final triviaExp = db.triviaQuestions.all.map((q) => q.experienceId).toSet();
    final booking = db.bookings.all.firstWhere(
      (x) =>
          x.userId == SeedIds.rohan &&
          x.status == BookingStatus.completed &&
          triviaExp.contains(x.experienceId) &&
          db.triviaQuestions
              .where((q) => q.experienceId == x.experienceId)
              .every((q) => db.triviaAttempts.where((a) => a.questionId == q.id && a.userId == SeedIds.rohan).isEmpty),
    );
    await h.visit(Routes.trivia(booking.code));
    await tester.pump(const Duration(seconds: 2));
    final q = db.triviaQuestions.where((q) => q.experienceId == booking.experienceId).first;
    final xpBefore = db.profiles.require(SeedIds.rohan).xp;
    await tester.tap(find.text(q.options[q.correctIndex]));
    await settle(tester);
    expect(find.text(q.explanation), findsOneWidget);
    expect(find.textContaining('Correct!'), findsOneWidget);
    expect(db.profiles.require(SeedIds.rohan).xp, xpBefore + 10);
  });

  testWidgets('Guess the place: a close spelling is accepted', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: const Size(430, 932));
    turnOnGames(h.backend);
    await h.visit(Routes.guessThePlace);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('WORTH 50 XP'), findsOneWidget);
    await tester.tap(find.textContaining('Reveal another clue'));
    await tester.pump();
    expect(find.text('WORTH 40 XP'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'banganaga');
    await tester.pump();
    await tester.ensureVisible(find.text('Guess'));
    await tester.pump();
    await tester.tap(find.text('Guess'));
    await settle(tester);
    expect(find.textContaining('+40 XP'), findsOneWidget);
  });

  testWidgets('Neighbourhood map: tapping a neighbourhood in the list selects it', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    turnOnGames(h.backend);
    await h.visit(Routes.neighbourhoodMap);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('explored in Mumbai'), findsOneWidget);
    final colaba = find.text('Colaba');
    await tester.ensureVisible(colaba.last);
    await tester.pump();
    await tester.tap(colaba.last);
    await tester.pump();
    expect(find.textContaining('Colaba ·'), findsOneWidget);
  });
}
