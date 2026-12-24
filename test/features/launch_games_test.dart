import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  testWidgets('At launch: areas and squad, no streaks, XP or other games', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
    for (final g in LaterGame.values) {
      expect(h.backend.db.featureFlags.get(g.key)?.enabled, g.onAtLaunch, reason: g.key);
    }
    await h.visit(Routes.passport);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('streak'), findsNothing);
    expect(find.text('SQUAD'), findsOneWidget);
    for (final gone in <String>['Play', 'My badges', 'Guess the place', 'Neighbourhood map', 'Story cards']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(find.textContaining('XP'), findsNothing);
    expect(find.textContaining('Level '), findsNothing);

    await h.visit(Routes.squad);
    expect(find.text('This week'), findsNothing, reason: 'the leaderboard is XP only');

    await h.visit(Routes.levels);
    expect(find.text('Coming later'), findsWidgets);
    expect(find.textContaining('XP'), findsNothing);

    await h.visit(Routes.profile);
    expect(find.text('XP'), findsNothing);
    expect(find.textContaining('treak'), findsNothing);
    expect(find.text('Gold stamps'), findsOneWidget);
    expect(find.text('Stamps'), findsOneWidget);
  });

  testWidgets('Turning streaks on brings them back, still counted', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
    turnOnGames(h.backend, <LaterGame>[LaterGame.streaks]);
    await h.visit(Routes.explore);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('5 months'), findsOneWidget);
    await h.visit(Routes.levels);
    expect(find.text('Your streak'), findsOneWidget);
    await h.visit(Routes.profile);
    expect(find.text('Months in a row'), findsOneWidget);
  });

  testWidgets('Turning XP on brings it back', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
    turnOnGames(h.backend, <LaterGame>[LaterGame.xpLevels]);
    await h.visit(Routes.passport);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Level '), findsWidgets);
    await h.visit(Routes.squad);
    expect(find.text('This week'), findsOneWidget);
  });
}
