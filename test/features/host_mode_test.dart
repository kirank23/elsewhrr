import 'dart:async';

import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

const Size _phone = Size(390, 844);

void main() {
  late AppHarness h;
  String top() => h.router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> settle(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> flip(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(AppSwitch).first);
    await tester.pump();
    await tester.tap(find.byType(AppSwitch).first);
    await settle(tester, 2);
  }

  Future<void> logOut(WidgetTester tester) async {
    await tapText(tester, 'Log out');
    await tapText(tester, 'Log out');
    await settle(tester);
    expect(top(), Routes.welcome);
    expect(h.backend.session, isNull);
  }

  Future<void> logIn(WidgetTester tester, String userId) async {
    final phone = h.backend.db.profiles.require(userId).phoneE164!.substring(3);
    await tapText(tester, 'Get started');
    await tester.enterText(find.byType(TextField).last, phone);
    await tester.pump();
    await tapText(tester, 'Send via WhatsApp');
    await tester.enterText(find.byType(TextField).last, '123456');
    await settle(tester, 2);
  }

  testWidgets('Hosting mode off opens Explore, and on opens Today', (tester) async {
    h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: _phone);
    await h.visit(Routes.host);
    unawaited(h.router.push(Routes.hostProfile));
    await settle(tester);
    await flip(tester);
    expect(h.backend.session!.hostMode, isFalse);
    expect(top(), Routes.explore);
    unawaited(h.router.push(Routes.profile));
    await settle(tester);
    await flip(tester);
    expect(h.backend.session!.hostMode, isTrue);
    expect(top(), Routes.host);
  });

  for (final hosting in <bool>[true, false]) {
    testWidgets('Logging back in keeps hosting mode ${hosting ? 'on' : 'off'}', (tester) async {
      h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: !hosting, size: _phone);
      await h.visit(hosting ? Routes.profile : Routes.hostProfile);
      await flip(tester);
      unawaited(h.router.push(hosting ? Routes.hostProfile : Routes.profile));
      await settle(tester);
      await logOut(tester);
      await logIn(tester, SeedIds.ravi);
      expect(top(), hosting ? Routes.host : Routes.explore);
      expect(h.backend.session!.hostMode, hosting);
    });
  }

  testWidgets('A guest who logs in after a host never sees host pages', (tester) async {
    h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: _phone);
    await h.visit(Routes.hostProfile);
    await logOut(tester);
    await logIn(tester, SeedIds.rohan);
    expect(top(), Routes.explore);
    expect(h.backend.session!.hostMode, isFalse);
  });
}
