import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/common/experience_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Deal cards have the most lines: two of title, the price and the offer.
void main() {
  for (final (width, scale) in <(double, double)>[(320, 1.3), (360, 1), (360, 2), (412, 1.3), (820, 1.3)]) {
    testWidgets('Deals fit at $width wide and ${scale}x text', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: Size(width, 1600), textScale: scale);
      await h.visit(Routes.deals);
      for (final tab in <String>['Tonight', 'Tomorrow', 'This weekend']) {
        await tester.ensureVisible(find.text(tab));
        await tester.tap(find.text(tab));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(tester.takeException(), isNull, reason: tab);
        if (tab == 'Tomorrow') expect(find.byType(ExperienceTile), findsWidgets);
      }
    });
  }
}
