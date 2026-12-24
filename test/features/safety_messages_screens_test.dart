import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/safety_states.dart';

void main() {
  late AppHarness h;
  late SafetyStates states;
  final launched = <String>[];

  Future<void> start(WidgetTester tester) async {
    launched.clear();
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') launched.add((call.arguments as Map<Object?, Object?>)['url']! as String);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    states = SafetyStates(h.backend);
  }

  String top() => h.router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> settle(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    final e = tester.takeException();
    expect(e, isNull, reason: e is FlutterError ? e.toStringDeep() : '$e');
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.last);
    await tester.pump();
    await tester.tap(f.last);
    await settle(tester);
  }

  Finder button(String label) => find.byWidgetPredicate((w) => w is AppButton && w.label == label, description: 'button "$label"');

  testWidgets('Trip day → SOS → 112, alert, live location, I’m safe', (tester) async {
    await start(tester);
    final db = h.backend.db;
    await h.visit(Routes.tripDay(SafetyStates.code));
    await settle(tester);
    await tap(tester, button('Go'));
    expect(launched.single, startsWith('https://www.google.com/maps/dir/?api=1&destination='));
    await tap(tester, button('SOS'));
    expect(top(), Routes.sos(SafetyStates.code));
    await tap(tester, find.text('Call 112'));
    expect(launched.last, 'tel:112', reason: 'straight to the dialler');
    expect(db.sosAlerts.all, isEmpty);

    // Nobody ticked: nothing to send.
    await tap(tester, find.text('Sunita Mehta'));
    await tap(tester, find.text('Elsewhrr safety team'));
    expect(tester.widget<AppButton>(button('Send alert with my location')).onPressed, isNull);
    await tap(tester, find.text('Elsewhrr safety team'));
    await tap(tester, button('Send alert with my location'));
    final alert = db.sosAlerts.all.single;
    expect((alert.notifyContacts, alert.notifyTeam), (false, true), reason: 'the unticked contact isn’t told');
    expect(find.text('Alert sent'), findsOneWidget);

    // Keeps sharing after leaving the screen.
    await h.visit(Routes.explore);
    await settle(tester, 31);
    expect(db.sosAlerts.require(alert.id).lat, isNot(alert.lat));
    await h.visit(Routes.sos(SafetyStates.code));
    await settle(tester);
    await tap(tester, button('I’m safe'));
    expect(db.sosAlerts.require(alert.id).status, SosStatus.safe);
    expect(find.text('Alert my people'), findsOneWidget);
    final last = db.sosAlerts.require(alert.id).lat;
    await settle(tester, 31);
    expect(db.sosAlerts.require(alert.id).lat, last, reason: 'sharing has stopped');
  });

  testWidgets('A failed alert says so and keeps 112 on screen', (tester) async {
    await start(tester);
    await tester.runAsync(() async {
      for (var i = 0; i < 3; i++) {
        final a = await states.raise();
        SafetyStates.ok(await states.safety.markSosSafe(a.id));
      }
    });
    await h.visit(Routes.sos(SafetyStates.code));
    await settle(tester);
    await tap(tester, button('Send alert with my location'));
    expect(find.textContaining('The alert wasn’t sent.'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
  });

  testWidgets('Trip day: the group says when it opens, then opens; Ravi opens the chat', (tester) async {
    await start(tester);
    await h.visit(Routes.tripDay(SafetyStates.code));
    await settle(tester);
    await tap(tester, button('Group'));
    expect(find.textContaining('6:00 pm'), findsOneWidget);
    expect(top(), Routes.tripDay(SafetyStates.code));
    await tap(tester, button('Host'));
    expect(top(), Routes.thread(states.chatId));
    final group = await tester.runAsync(states.openGroup);
    await settle(tester, 4);
    await h.visit(Routes.tripDay(SafetyStates.code));
    await settle(tester);
    await tap(tester, button('Group'));
    expect(top(), Routes.thread(group!));
  });

  testWidgets('Inbox → chat → send → report the message and block', (tester) async {
    await start(tester);
    await h.visit(Routes.profile);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Hosts and trip groups'), 300, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Hosts and trip groups'));
    expect(top(), Routes.messages);
    await tap(tester, find.text('Ravi · host'));
    expect(top(), Routes.thread(states.chatId));
    await tap(tester, find.text('Running 5 min late'));
    expect(h.backend.db.messages.where((m) => m.conversationId == states.chatId && m.body == 'Running 5 min late'), hasLength(1));
    await tap(tester, find.bySemanticsLabel('Report or block'));
    expect(top(), startsWith('/report/message/'));
    expect(tester.widget<AppButton>(button('Send report')).onPressed, isNull, reason: 'pick a reason first');
    await tap(tester, find.text('Asks to pay or chat outside Elsewhrr'));
    await tap(tester, find.textContaining('Also block'));
    await tap(tester, button('Send report'));
    expect(top(), Routes.thread(states.chatId));
    expect(find.byType(ChatComposer), findsNothing);
    expect(button('Get help'), findsOneWidget);

    await h.visit(Routes.accountSettings);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Blocked people'), 300, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Blocked people'));
    expect(find.textContaining('from a chat'), findsOneWidget);
    await tap(tester, button('Unblock').first);
    await settle(tester, 4);
    await tap(tester, button('Unblock'));
    expect(findHeadline('Nobody blocked'), findsOneWidget);
  });

  testWidgets('Reviews: Report opens the report page', (tester) async {
    await start(tester);
    await h.visit(Routes.experienceReviews('koli-village-sunrise-walk'));
    await settle(tester);
    await tap(tester, button('Report').first);
    expect(top(), startsWith('/report/review/'));
    expect(find.text('Spam, ads or a fake review'), findsOneWidget);
  });

  testWidgets('Data and privacy: connect Google, ask for my data', (tester) async {
    await start(tester);
    await h.visit(Routes.privacy);
    await settle(tester);
    expect(find.text('Not connected'), findsNWidgets(2));
    await tap(tester, find.text('Google'));
    await tap(tester, find.text('Connect'));
    expect(find.text('Connected'), findsOneWidget);
    await tap(tester, find.text('Download my data'));
    expect(find.text('Preparing your file…'), findsOneWidget);
    await settle(tester, 6);
    expect(find.textContaining('Tap to save it'), findsOneWidget);
  });
}
