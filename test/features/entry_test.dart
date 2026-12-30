import 'dart:async';

import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/auth_repository.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

const String _koli = 'koli-village-sunrise-walk';
const Size phone = Size(390, 844);
const String _newPhone = '9000012345';

void main() {
  late AppHarness h;

  /// The address of the screen on top, pushed pages included.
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

  Future<void> signInWithOtp(WidgetTester tester, String phone) async {
    await tester.enterText(find.byType(TextField).last, phone);
    await tester.pump();
    await tapText(tester, 'Send via WhatsApp');
    await tester.enterText(find.byType(TextField).last, '123456');
    await settle(tester, 2);
  }

  Future<void> completeSetup(WidgetTester tester, {bool dealAlerts = false, String? friendCode}) async {
    expect(top(), Routes.setup);
    await tester.enterText(find.byType(TextField).first, 'Meera Shah');
    if (friendCode != null) await tester.enterText(find.byType(TextField).last, friendCode);
    await tester.pump();
    if (find.text('Mumbai').evaluate().isNotEmpty) await tapText(tester, 'Mumbai');
    await tapText(tester, 'Treks');
    expect(tester.widgetList<AppSwitch>(find.byType(AppSwitch)).first.value, isFalse, reason: 'deal alerts are opt-in');
    if (dealAlerts) {
      await tester.ensureVisible(find.byType(AppSwitch).first);
      await tester.pump();
      await tester.tap(find.byType(AppSwitch).first);
      await tester.pump();
    }
    await tapText(tester, 'Start exploring');
    await settle(tester, 2);
  }

  Future<void> openKoliAsVisitor(WidgetTester tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await settle(tester);
    await tapText(tester, 'Explore');
    expect(top(), Routes.explore);
    unawaited(h.router.push(Routes.experience(_koli)));
    await settle(tester, 2);
  }

  test('my_session_state: welcome, profile_setup or home', () async {
    final (b, _, _) = await testBackend();
    final state = MockFunctions(b).mySessionState;
    expect(state(null).startScreen, StartScreen.welcome);
    expect(state(SeedIds.rohan).startScreen, StartScreen.home);
    expect(state(SeedIds.ravi).hostId, isNotNull);
    b.db.profiles.update(SeedIds.rohan, (p) => p.copyWith(fullName: ''));
    expect(state(SeedIds.rohan).startScreen, StartScreen.profileSetup);
  });

  testWidgets('Codes go by WhatsApp only while SMS is off', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.login);
    expect(find.text('Send via WhatsApp'), findsOneWidget);
    expect(find.text('Send via SMS'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('Returning user goes from OTP straight to Home', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await settle(tester);
    await tapText(tester, 'Get started');
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(top(), Routes.explore);
  });

  for (final optIn in <bool>[false, true]) {
    testWidgets('New user sets up a profile; deal alerts ${optIn ? 'on when chosen' : 'off by default'}', (tester) async {
      h = await AppHarness.pump(tester, size: phone);
      await settle(tester);
      await tapText(tester, 'Get started');
      await signInWithOtp(tester, _newPhone);
      await completeSetup(tester, dealAlerts: optIn);
      expect(top(), Routes.explore);
      final db = h.backend.db;
      final me = h.backend.meId;
      final prefs = db.notificationPreferences.get(me)!;
      expect(prefs.deals, optIn);
      expect(prefs.whatsappOffers, isFalse);
      expect(prefs.tripReminders, isTrue);
      expect(prefs.friendActivity, isTrue, reason: 'the switch only covers deal alerts');
      expect(db.consents.firstWhere((c) => c.userId == me && c.key == 'marketing')!.granted, optIn);
    });
  }

  testWidgets('A friend’s code at sign-up: a wrong one is fixed there, a right one pays', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await settle(tester);
    await tapText(tester, 'Get started');
    await signInWithOtp(tester, _newPhone);
    await completeSetup(tester, friendCode: 'NOPE');
    expect(top(), Routes.setup);
    expect(find.textContaining('We don’t know that code'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'ROHAN200');
    await tapText(tester, 'Start exploring');
    await settle(tester, 2);
    expect(top(), Routes.explore);
    expect(h.backend.creditBalance(h.backend.meId), 20000);
  });

  testWidgets('An invite link carries the code through sign-up', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.fromDeepLink('https://elsewhrr.com/invite/rohan200'));
    expect(top(), Routes.login);
    expect(find.text(SignInReason.invite.prompt), findsOneWidget);
    await signInWithOtp(tester, _newPhone);
    expect(find.text('ROHAN200'), findsOneWidget);
    await completeSetup(tester);
    expect(top(), Routes.invite);
    expect(find.text('You joined with Rohan’s code'), findsOneWidget);
  });

  testWidgets('An invite link fills in the code for someone signed in', (tester) async {
    h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1800));
    final db = h.backend.db;
    final p = db.profiles.require(SeedIds.rohan);
    db.profiles.put(p.copyWith(id: 'new-guest', fullName: 'Meera Shah', username: 'meera', phoneE164: null, email: null, referralCode: 'MEERA1'));
    await tester.runAsync(
      () => h.backend.setSession(const AppSession(userId: 'new-guest', phoneE164: null, roles: <AppRole>{AppRole.customer}, needsProfileSetup: false)),
    );
    await h.visit('/invite/ROHAN200');
    await settle(tester);
    expect(find.text('Have a friend’s code?'), findsOneWidget);
    await tapText(tester, 'Add');
    expect(find.text('You joined with Rohan’s code'), findsOneWidget);
    expect(h.backend.creditBalance('new-guest'), 20000);
  });

  for (final (who, number, landing) in <(String, String, String)>[
    ('a guest', SeedIds.rohanPhone, Routes.hostApply),
    ('an existing host', SeedIds.raviPhone, Routes.host),
  ]) {
    testWidgets('Become a host asks for sign-in, then takes $who to the right place', (tester) async {
      h = await AppHarness.pump(tester, size: phone);
      await settle(tester);
      await tapText(tester, 'Become a host');
      expect(top(), Routes.login);
      expect(find.text(SignInReason.host.prompt), findsOneWidget);
      await signInWithOtp(tester, number.substring(3));
      expect(top(), landing);
    });
  }

  testWidgets('Become a host: a new user sets up a profile, then applies', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await settle(tester);
    await tapText(tester, 'Become a host');
    await signInWithOtp(tester, _newPhone);
    await completeSetup(tester);
    expect(top(), Routes.hostApply);
  });

  testWidgets('Become a host: the phone\'s Back returns to Welcome', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await settle(tester);
    await tapText(tester, 'Become a host');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(top(), Routes.welcome);
  });

  testWidgets('Booking signed out: returning user goes on to checkout', (tester) async {
    await openKoliAsVisitor(tester);
    await tester.tap(find.textContaining('Check dates').last);
    await settle(tester);
    await tapText(tester, 'Continue');
    expect(top(), Routes.login);
    expect(find.text(SignInReason.book.prompt), findsOneWidget);
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(top(), startsWith('/checkout/'), reason: 'no second Continue');
    expect(h.backend.meId, SeedIds.rohan);
    h.router.pop();
    await settle(tester);
    h.router.pop();
    await settle(tester);
    h.router.pop();
    await settle(tester);
    expect(top(), Routes.explore, reason: 'the back stack survives sign-in');
  });

  testWidgets('Booking signed out: new user sets up, then goes on to checkout', (tester) async {
    await openKoliAsVisitor(tester);
    await tester.tap(find.textContaining('Check dates').last);
    await settle(tester);
    await tapText(tester, 'Continue');
    await signInWithOtp(tester, _newPhone);
    expect(top(), Routes.setup);
    expect(find.text('Treks'), findsNothing, reason: 'interests can wait');
    expect(find.byType(AppSwitch), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Meera Shah');
    await tapText(tester, 'Continue to payment');
    await settle(tester, 2);
    expect(top(), startsWith('/checkout/'));
    h.router.pop();
    await settle(tester);
    expect(top(), Routes.pickDate(_koli));
  });

  testWidgets('Saving signed out: the heart is saved after sign-in', (tester) async {
    await openKoliAsVisitor(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('wishlist', caseSensitive: false)).first);
    await settle(tester);
    expect(find.text(SignInReason.save.prompt), findsOneWidget);
    await signInWithOtp(tester, _newPhone);
    await completeSetup(tester);
    expect(top(), Routes.experience(_koli));
    expect(h.backend.db.wishlists.where((w) => w.userId == h.backend.meId).map((w) => w.experienceId), <String>[SeedIds.experience(_koli)]);
  });

  testWidgets('Saving signed out: something already on the wishlist stays on it', (tester) async {
    await openKoliAsVisitor(tester);
    final db = h.backend.db;
    final id = SeedIds.experience(_koli);
    db.wishlists.put(Wishlist(userId: SeedIds.rohan, experienceId: id, createdAt: h.backend.now));
    await tester.tap(find.bySemanticsLabel(RegExp('wishlist', caseSensitive: false)).first);
    await settle(tester);
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(db.wishlists.contains('${SeedIds.rohan}|$id'), isTrue);
  });

  testWidgets('Asking for help signed out returns to the same help page', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.help);
    await tester.scrollUntilVisible(find.textContaining('Chat with us'), 300, scrollable: find.byType(Scrollable).last);
    await tapText(tester, 'Chat with us');
    expect(find.text(SignInReason.message.prompt), findsOneWidget);
  });

  testWidgets('Backing out of Profile setup returns to browsing; booking asks again', (tester) async {
    await openKoliAsVisitor(tester);
    await tester.tap(find.textContaining('Check dates').last);
    await settle(tester);
    await tapText(tester, 'Continue');
    await signInWithOtp(tester, _newPhone);
    expect(top(), Routes.setup);
    await tester.tap(find.bySemanticsLabel('Back').last);
    await settle(tester);
    expect(top(), Routes.pickDate(_koli));
    await tapText(tester, 'Continue');
    await tester.enterText(find.byType(TextField).first, 'Meera Shah');
    await tapText(tester, 'Continue to payment');
    await settle(tester, 2);
    expect(top(), startsWith('/checkout/'));
  });

  testWidgets('Backing out of sign-in returns to browsing', (tester) async {
    await openKoliAsVisitor(tester);
    await tester.tap(find.textContaining('Check dates').last);
    await settle(tester);
    await tapText(tester, 'Continue');
    h.router.pop();
    await settle(tester);
    expect(top(), Routes.pickDate(_koli));
    expect(h.backend.session, isNull);
  });

  testWidgets('Personal pages open after sign-in, pushed or deep linked', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.explore);
    unawaited(h.router.push(Routes.notifications));
    await settle(tester);
    expect(top(), Routes.login);
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(top(), Routes.notifications);
    expect(h.router.canPop(), isTrue);
  });

  testWidgets('Deep link to a squad asks for sign-in, then opens it', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.squad);
    expect(find.text(SignInReason.squad.prompt), findsOneWidget);
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(top(), Routes.squad);
  });

  testWidgets('Trips and Passport tabs offer Log in to visitors', (tester) async {
    h = await AppHarness.pump(tester, size: phone);
    await h.visit(Routes.trips);
    expect(findHeadline('Your bookings live here'), findsOneWidget);
    await h.visit(Routes.passport);
    await settle(tester);
    expect(findHeadline('Your sidequests are waiting'), findsOneWidget);
    await tapText(tester, 'Log in');
    await signInWithOtp(tester, SeedIds.rohanPhone.substring(3));
    expect(top(), Routes.passport);
  });

  for (final (who, userId, base) in <(String, String, String)>[('guest', SeedIds.rohan, Routes.explore), ('host', SeedIds.ravi, Routes.host)]) {
    testWidgets('Logging out goes to Welcome ($who)', (tester) async {
      h = await AppHarness.pump(tester, userId: userId, hostMode: who == 'host', size: phone);
      await h.visit(base);
      unawaited(h.router.push(Routes.profile));
      await settle(tester);
      await tester.scrollUntilVisible(find.text('Log out'), 300, scrollable: find.byType(Scrollable).last);
      await tapText(tester, 'Log out');
      await tapText(tester, 'Log out');
      expect(top(), Routes.welcome);
    });
  }

  testWidgets('Entry screens fit 320 dp at 130% text', (tester) async {
    h = await AppHarness.pump(tester, size: const Size(320, 690), textScale: 1.3);
    for (final l in <String>[
      Routes.welcome,
      Routes.signIn(reason: SignInReason.book),
      Routes.explore,
      Routes.trips,
      Routes.passport,
      Routes.help,
      Routes.mystery,
    ]) {
      await h.visit(l);
    }
  });
}
