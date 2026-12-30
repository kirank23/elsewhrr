import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('Checkout shows the golden numbers: 4 × ₹899, MONSOON20, total ₹2,877', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final db = h.backend.db;
    final koli = SeedIds.experience('koli-village-sunrise-walk');
    final dealSlots = db.slotDiscounts.all.where((d) => d.isActive).map((d) => d.slotId).toSet();
    final slot = db.slots.all.firstWhere(
      (s) => s.experienceId == koli && s.startsAt.isAfter(h.backend.now) && !dealSlots.contains(s.id) && s.capacity - s.seatsBooked - s.seatsHeld >= 4,
    );
    await h.visit(Routes.checkout(slot.id));

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Default is 2 guests; go to 4.
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle();
    expect(find.text('₹899 × 4 guests'), findsOneWidget);
    expect(find.text('₹3,596'), findsWidgets);

    await tester.ensureVisible(find.text('Promo code'));
    await settle();
    await tester.tap(find.text('Promo code'));
    await settle();
    await tester.ensureVisible(find.text('Apply'));
    await tester.enterText(find.byType(TextField).first, 'monsoon20');
    await tester.tap(find.text('Apply'));
    await settle();
    expect(find.text('MONSOON20 applied · −₹719'), findsOneWidget);
    expect(find.text('₹2,877'), findsWidgets);
    expect(find.textContaining('Pay ₹2,877'), findsOneWidget);
  });
}
