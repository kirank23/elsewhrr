import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/booking/split_waiting_screen.dart';
import 'package:elsewhrr/features/passport/ui/tier_up.dart';
import 'package:elsewhrr/features/trips/my_trips_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// The investor demo flow (BUILD_PROMPT §12), shared by the fast widget test
/// and integration_test/demo_flow_test.dart:
/// login (OTP 123456) → Home → Koli walk → Checkout 4 guests, split,
/// MONSOON20 → pay (success) → Booking confirmed → My trips →
/// Demo: host checks in → the walk counts toward its Passport area.
Future<void> runDemoFlow(WidgetTester tester) async {
  final h = await AppHarness.pump(tester, size: const Size(430, 932));
  final db = h.backend.db;

  Future<void> settle([int seconds = 1]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  // Centre the target: the floating top bar covers the top of scroll views.
  Future<void> reveal(Finder f) async {
    final ctx = tester.element(f);
    if (Scrollable.maybeOf(ctx) != null) await Scrollable.ensureVisible(ctx, alignment: 0.5);
    await tester.pump();
  }

  Future<void> tapText(String text) async {
    final f = find.text(text).last;
    await reveal(f);
    await tester.tap(f);
    await settle();
  }

  // 1. Login with OTP 123456.
  await settle();
  await tapText('Get started');
  await tester.enterText(find.byType(TextField).first, SeedIds.rohanPhone.substring(3));
  await tester.pump();
  await tapText('Send via WhatsApp');
  await settle(2);
  await tester.enterText(find.byType(TextField).first, '123456');
  await settle(2);
  expect(h.router.routerDelegate.currentConfiguration.uri.path, Routes.explore, reason: 'signed in lands on Explore');

  // 2. Home → Koli village sunrise walk.
  await h.visit(Routes.experience('koli-village-sunrise-walk'));
  await settle();
  expect(findHeadline('Koli village sunrise walk'), findsWidgets);

  // 3. Checkout: 4 guests, split, MONSOON20.
  final koli = SeedIds.experience('koli-village-sunrise-walk');
  final dealSlots = db.slotDiscounts.all.where((d) => d.isActive).map((d) => d.slotId).toSet();
  final slot = db.slots.all.firstWhere(
    (s) => s.experienceId == koli && s.startsAt.isAfter(h.backend.now) && !dealSlots.contains(s.id) && s.capacity - s.seatsBooked - s.seatsHeld >= 4,
  );
  await h.visit(Routes.checkout(slot.id));
  await settle();
  await tester.tap(find.byIcon(Icons.add_rounded));
  await settle();
  await tester.tap(find.byIcon(Icons.add_rounded));
  await settle();
  expect(find.text('₹899 × 4 guests'), findsOneWidget);
  await tapText('Split with friends');
  // Split sheet: pick the three friends, then split 4 ways.
  for (final name in <String>['Aditi Rao', 'Sahil Khan', 'Neha Iyer']) {
    await tapText(name);
  }
  await tapText('Split 4 ways');
  await tapText('Promo code');
  final promoField = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. MONSOON20');
  await reveal(promoField);
  await tester.enterText(promoField, 'MONSOON20');
  await tapText('Apply');
  await settle(2);
  expect(find.text('MONSOON20 applied · −₹719'), findsOneWidget);

  // 4. Pay → mock gateway → Success.
  final pay = find.byWidgetPredicate((w) => w is AppButton && w.label.startsWith('Pay ₹720'));
  await reveal(pay.last);
  await tester.tap(pay.last);
  await settle(2);
  final gpay = find.text('Google Pay');
  if (gpay.evaluate().isNotEmpty) {
    await tester.tap(gpay.first);
    await settle(2);
  }
  final success = find.byKey(const Key('gateway_success'));
  if (success.evaluate().isNotEmpty) {
    await tester.tap(success);
  }
  await settle(4);
  expect(find.byType(SplitWaitingScreen), findsOneWidget, reason: 'a split booking waits for friends');
  final booking = db.bookings.all.where((b) => b.userId == SeedIds.rohan && b.slotId == slot.id).single;
  expect(booking.totalPaise, 287700);
  expect(booking.isSplit, isTrue);

  // 5. My trips.
  await h.visit(Routes.trips);
  await settle();
  expect(find.byType(MyTripsScreen), findsOneWidget);
  expect(find.text('Koli village sunrise walk'), findsWidgets);

  // 6. Demo: friends pay, then the host checks Rohan in → celebration.
  await h.visit(Routes.demo);
  await settle();
  await tapText('All friends pay');
  await settle(2);
  expect(db.bookings.get(booking.id)!.status, BookingStatus.confirmed);
  await tapText('Host checks Rohan in');
  await settle(4);
  expect(find.byType(GoldStampScreen), findsNothing, reason: 'one quest doesn’t turn an area gold');

  // 7. The walk's area has moved on by one quest.
  final quest = db.areaQuests.firstWhere((q) => q.experienceId == koli)!;
  final area = db.areas.require(quest.areaId);
  expect(db.userAreaQuestCompletions.where((c) => c.userId == SeedIds.rohan && c.questId == quest.id), hasLength(1));
  final done = db.userAreaQuestCompletions.where((c) => c.userId == SeedIds.rohan && db.areaQuests.require(c.questId).areaId == area.id).length;
  final live = db.areaQuests.where((q) => q.areaId == area.id && q.isLive).length;
  final goldAt = live < 10 ? live : 10;
  await h.visit(Routes.area(area.slug));
  await settle(2);
  expect(find.text('$done of $goldAt quests'), findsOneWidget);
}
