import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/discover/category_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('The icon in the search bar lists every category and opens search with one picked', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    await h.visit(Routes.explore);
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.bySemanticsLabel('Categories'));
    await settle();
    expect(h.router.routerDelegate.currentConfiguration.last.matchedLocation, Routes.explore, reason: 'the icon does not open search itself');
    for (final c in h.backend.db.categories.all) {
      expect(CategoryArt.drawn, contains(c.icon), reason: '${c.name} has its own picture');
      expect(find.text(c.name), findsWidgets, reason: c.name);
    }
    final food = h.backend.db.categories.all.firstWhere((c) => c.id == 'food');
    await tester.tap(find.text(food.name).last);
    await settle();
    final top = h.router.routerDelegate.currentConfiguration.last;
    expect(top.matchedLocation, Routes.searchPath);
  });
}
