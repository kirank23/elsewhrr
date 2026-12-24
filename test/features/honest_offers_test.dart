import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/common/experience_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

const _koli = 'koli-village-sunrise-walk';

/// Prices, refunds and rewards say only what is true.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('A price with no refund never says free cancellation', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 9000));
    await h.visit(Routes.experience(_koli));
    await settle(tester);
    // The deal is tomorrow, inside the 24 hours.
    expect(find.text('No refund at this price'), findsOneWidget);
    expect(find.text('Free cancellation'), findsNothing);
    expect(find.text('Free cancellation on later dates'), findsOneWidget);
  });

  testWidgets('Free cancellation shows when the price has it', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 9000));
    final db = h.backend.db;
    final e = db.experiences.firstWhere((e) => e.slug == _koli)!;
    db.experiences.put(e.copyWith(cancellationHours: 1));
    await h.visit(Routes.experience(_koli));
    await settle(tester);
    expect(find.text('Free cancellation'), findsNWidgets(2));
    expect(find.text('No refund at this price'), findsNothing);
  });

  testWidgets('Explore: day shortcuts open results, and rows open with different cards', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 5000));
    await settle(tester);
    final leads = <String, List<String>>{};
    for (final t in tester.widgetList<ExperienceTile>(find.byType(ExperienceTile))) {
      leads.putIfAbsent(t.heroScope, () => <String>[]).add(t.vm.experience.id);
    }
    final all = leads['all']!.take(2);
    expect(leads['popular']!.take(2).toSet().intersection(all.toSet()), isEmpty);
    await tester.tap(find.text('This weekend'));
    await settle(tester);
    expect(h.router.state.uri.path, Routes.searchResultsPath);
    expect(h.router.state.uri.queryParameters['weekend'], '1');
  });

  testWidgets('Invite: the total matches the rewards listed', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 2000));
    await h.visit(Routes.invite);
    await settle(tester);
    expect(find.text('+₹200'), findsNWidgets(2));
    expect(find.text('₹400'), findsOneWidget);
  });
}
