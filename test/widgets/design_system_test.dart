import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/demo/design_system_screen.dart';
import 'package:elsewhrr/features/host/calendar_slots_screen.dart';
import 'package:elsewhrr/features/host/host_messages_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('A lone button in the bottom bar keeps its own height', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    await h.visit(Routes.help);
    expect(tester.getSize(find.byType(StickyBar)).height, lessThan(120));
  });

  testWidgets('A headline reads as one label to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Center(child: HighlightText('Where to this weekend?'))));
    expect(find.bySemanticsLabel('Where to this weekend?'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Design system screen lists the widgets at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 4200), textScale: 1.3);
    await h.visit(Routes.designSystem);
    expect(find.byType(DesignSystemScreen), findsOneWidget);
    expect(find.byType(TicketCard), findsOneWidget);
    expect(find.text('Pay ₹2,877'), findsOneWidget);
  });

  testWidgets('Host tabs open Calendar, Inbox and Earnings', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(390, 844));
    await h.visit(Routes.host);
    Future<String> tab(IconData icon) async {
      await tester.tap(find.descendant(of: find.byType(FloatingPillNav), matching: find.byIcon(icon)));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(tester.takeException(), isNull);
      return h.router.routerDelegate.currentConfiguration.uri.path;
    }

    expect(await tab(Icons.calendar_month_outlined), Routes.hostCalendar);
    expect(find.byType(CalendarSlotsScreen), findsOneWidget);
    expect(await tab(Icons.chat_bubble_outline_rounded), Routes.hostMessages);
    expect(find.byType(HostMessagesScreen), findsOneWidget);
    expect(await tab(Icons.account_balance_wallet_outlined), Routes.hostEarnings);
  });
}
