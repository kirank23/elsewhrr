import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  testWidgets('At launch: quests and streaks, no XP, badge grid or other games', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2400));
    for (final g in LaterGame.values) {
      expect(h.backend.db.featureFlags.get(g.key)?.enabled, isFalse, reason: g.key);
    }
    await h.visit(Routes.passport);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('month streak'), findsOneWidget);
    expect(find.text('Mumbai Monsoon Trail'), findsOneWidget, reason: 'the featured quest, once');
    expect(find.text('More quests'), findsOneWidget);
    for (final gone in <String>['Play', 'My badges', 'Guess the place', 'Squad']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(find.textContaining('XP'), findsNothing);
    expect(find.textContaining('Level '), findsNothing);

    await h.visit(Routes.levels);
    expect(find.text('Your streak'), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);

    await h.visit(Routes.guessThePlace);
    expect(find.text('Coming later'), findsOneWidget, reason: 'an old link to a game that is off');

    await h.visit(Routes.profile);
    expect(find.text('XP'), findsNothing);
    expect(find.text('Month streak'), findsOneWidget);
  });

  testWidgets('Turning a game on brings it back', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2400));
    turnOnGames(h.backend, <LaterGame>[LaterGame.guessThePlace, LaterGame.xpLevels]);
    await h.visit(Routes.passport);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Guess the place'), findsOneWidget);
    expect(find.textContaining('Level '), findsWidgets);
    await h.visit(Routes.guessThePlace);
    expect(find.text('Coming later'), findsNothing);
  });
}
