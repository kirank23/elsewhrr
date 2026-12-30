import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/discover/your_trip_card.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/safety_states.dart';
import '../support/test_backend.dart';

void main() {
  Future<void> settle(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    final e = tester.takeException();
    expect(e, isNull, reason: e is FlutterError ? e.toStringDeep() : '$e');
  }

  Finder inCard(String text) => find.descendant(of: find.byType(YourTripCard), matching: find.textContaining(text));
  Finder button(String label) => find.byWidgetPredicate((w) => w is AppButton && w.label == label, description: 'button "$label"');

  testWidgets('Your trip is on Home the day before, and the reminder and group chat come at 6 pm', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 1400), textScale: 1.3);
    final states = SafetyStates(h.backend);
    await h.visit(Routes.explore);
    await settle(tester);
    expect(find.text('Your trip'), findsOneWidget);
    expect(inCard('TOMORROW'), findsOneWidget);
    expect(inCard('Worli Koliwada'), findsOneWidget);
    expect(inCard('Bring: comfortable shoes'), findsOneWidget);
    expect(inCard('Ravi’s updates show here on the day'), findsOneWidget);
    expect(tester.widget<AppButton>(button('Chat opens 6 pm')).onPressed, isNull);

    Iterable<String> reminders() =>
        h.backend.db.notifications.where((n) => n.userId == SeedIds.rohan && n.deepLink == Routes.tripDay(SafetyStates.code)).map((n) => n.title);
    await tester.runAsync(states.fns.tick);
    expect(reminders(), isEmpty, reason: 'not before 6 pm');

    states.advance(const Duration(hours: 8));
    await tester.runAsync(states.fns.tick);
    await tester.runAsync(states.fns.tick);
    expect(reminders(), <String>['Tomorrow, 6:00 am: Koli village sunrise walk'], reason: 'once');
    await settle(tester);
    await tester.ensureVisible(button('Group chat'));
    await settle(tester);
    await tester.tap(button('Group chat'));
    await settle(tester);
    expect(h.router.routerDelegate.currentConfiguration.last.matchedLocation, startsWith('/messages/'));
  });

  testWidgets('The host says they are late; guests see it on Home and Trip day', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(390, 1200));
    final states = SafetyStates(h.backend);
    final slotId = states.koli.slotId;
    await h.visit(Routes.checkIn(slotId));
    expect(find.text('Running late'), findsNothing, reason: 'too early');
    expect(find.textContaining('you can tell guests you’re on your way'), findsOneWidget);

    states.advance(const Duration(hours: 17, minutes: 30)); // 3:30 am on the day
    await settle(tester);
    await tester.tap(find.text('Running late'));
    await settle(tester);
    expect(h.backend.db.slots.require(slotId).hostStatus, HostLiveStatus.runningLate);
    expect(h.backend.db.notifications.where((n) => n.userId == SeedIds.rohan && n.title == 'Ravi is running late'), hasLength(1));

    await tester.runAsync(() => signIn(h.backend, SeedIds.rohan));
    await h.visit(Routes.explore);
    await settle(tester);
    expect(inCard('STARTS IN 2H 30M'), findsOneWidget);
    expect(inCard('Ravi is running late · 3:30 am'), findsOneWidget);
    await h.visit(Routes.tripDay(SafetyStates.code));
    expect(find.text('Ravi is running late · 3:30 am'), findsOneWidget);
  });

  testWidgets('Checkout: WhatsApp reminder and calendar are on; either can be turned off', (tester) async {
    final calendar = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('add_2_calendar'), (call) async {
      calendar.add(call.method);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('add_2_calendar'), null));
    for (final off in <String?>[null, 'Remind me on WhatsApp']) {
      calendar.clear();
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1400));
      final db = h.backend.db;
      final koli = db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
      final slot =
          (db.slots.where((s) => s.experienceId == koli.id && s.status == SlotStatus.open && s.startsAt.isAfter(h.backend.clock.now())).toList()
                ..sort((a, b) => b.startsAt.compareTo(a.startsAt)))
              .first;
      await h.visit(Routes.checkout(slot.id));
      expect(find.text('The evening before. No offers.'), findsOneWidget);
      if (off != null) {
        await tester.ensureVisible(find.text(off));
        await tester.tap(find.text(off));
        await settle(tester);
      }
      await tester.tap(find.byWidgetPredicate((w) => w is AppButton && w.label.startsWith('Pay ₹')));
      await settle(tester, 2);
      await tester.tap(find.text('Google Pay'));
      await settle(tester, 2);
      await tester.tap(find.byKey(const Key('gateway_success')));
      await settle(tester, 4);
      expect(find.text('You’re going!'), findsOneWidget);
      final b = db.bookings.where((b) => b.userId == SeedIds.rohan && b.slotId == slot.id).single;
      expect(b.whatsappReminder, off == null);
      expect(find.text(off == null ? 'We’ll remind you the evening before, here and on WhatsApp.' : 'We’ll remind you the evening before.'), findsOneWidget);
      expect(calendar, <String>['add2Cal'], reason: 'opens once, after the celebration');
      await settle(tester, 3);
      expect(calendar, hasLength(1));
    }
  });
}
