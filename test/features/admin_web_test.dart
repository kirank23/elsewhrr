import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/money.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/admin_repository.dart';
import 'package:elsewhrr/data/repositories/booking_repository.dart';
import 'package:elsewhrr/data/repositories/payment_gateway.dart';
import 'package:elsewhrr/domain/broadcast/weekend_drop_rules.dart';
import 'package:elsewhrr/domain/discovery/ranking.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  group('admin backend', () {
    late MockBackend b;
    late MockFunctions fns;
    late FixedClock clock;
    late MockDatabase db;
    late MockAdminRepository admin;

    setUp(() async {
      final (backend, f, c) = await testBackend();
      b = backend;
      fns = f..verifyPayment.capturedDelay = Duration.zero;
      clock = c;
      db = b.db;
      admin = MockAdminRepository(b, fns);
      await signIn(b, SeedIds.asha);
    });

    PaymentIssue issue(PaymentIssueKind k) => db.paymentIssues.firstWhere((i) => i.kind == k)!;

    test('payouts need two different finance admins', () async {
      final batch = await admin.watchPayoutBatch().first;
      expect(batch.friday.ist.weekday, DateTime.friday);
      expect(batch.ready, isNotEmpty);
      final ids = <String>[for (final r in batch.ready) ...r.payoutIds];

      expect((await admin.approvePayoutBatch()).valueOrNull, 0, reason: 'Friday is tomorrow');
      expect((await admin.approvePayoutBatch()).failureOrNull, isNotNull, reason: 'the same person twice');
      expect((await admin.watchPayoutBatch().first).approvedByMe, isTrue);

      await signIn(b, SeedIds.priya);
      expect((await admin.approvePayoutBatch()).failureOrNull, isNotNull, reason: 'support staff can’t approve');

      await signIn(b, SeedIds.farah);
      expect((await admin.approvePayoutBatch()).valueOrNull, 0, reason: 'approved, but not Friday yet');
      expect(db.payouts.where((p) => ids.contains(p.id) && p.status == PayoutStatus.paid), isEmpty);

      clock.advance(batch.friday.difference(b.now));
      await fns.tick();
      expect(db.payouts.where((p) => ids.contains(p.id)).every((p) => p.status == PayoutStatus.paid), isTrue);
      expect(db.adminAuditLog.where((a) => a.action == 'payouts.approve').length, 2);
    });

    test('a dispute holds that payout; accepting it refunds the guest and reverses the payout', () async {
      final d = issue(PaymentIssueKind.dispute);
      final batch = await admin.watchPayoutBatch().first;
      final held = db.payouts.firstWhere((p) => p.bookingId == d.bookingId)!;
      expect(batch.rows.expand((r) => r.payoutIds), isNot(contains(held.id)));
      expect(batch.rows.any((r) => r.heldPaise == held.amountPaise), isTrue);

      await admin.resolvePaymentIssue(d.id, PaymentIssueAction.sendProof);
      expect(db.paymentIssues.require(d.id).status, PaymentIssueStatus.waiting);
      expect(fns.releasePayouts.held(held), isTrue, reason: 'still held while the bank decides');

      await admin.resolvePaymentIssue(d.id, PaymentIssueAction.acceptAndRefund);
      expect(db.paymentIssues.require(d.id).status, PaymentIssueStatus.resolved);
      expect(db.payouts.require(held.id).status, PayoutStatus.reversed);
      expect(db.refunds.where((r) => r.bookingId == d.bookingId && r.reason == 'Chargeback accepted'), hasLength(1));
    });

    test('a bounced refund can go back as credits', () async {
      final i = issue(PaymentIssueKind.refundFailed);
      final guest = db.bookings.require(i.bookingId!).userId;
      expect(db.refunds.require(i.refundId!).status, RefundStatus.failed);
      expect((await admin.resolvePaymentIssue(i.id, PaymentIssueAction.offerAnotherDate)).failureOrNull, isNotNull, reason: 'not for this kind');
      await admin.resolvePaymentIssue(i.id, PaymentIssueAction.giveCredits);
      expect(db.creditLedger.where((c) => c.userId == guest && c.amountPaise == i.amountPaise && c.bookingId == i.bookingId), hasLength(1));
      expect(db.paymentIssues.require(i.id).resolution, contains('credits'));
      expect(db.adminAuditLog.all.any((a) => a.targetId == i.id), isTrue);
    });

    test('money that arrives after the hold ended is returned and logged', () async {
      await signIn(b, SeedIds.rohan);
      final slot = b.upcomingSlots(SeedIds.experience('koli-village-sunrise-walk')).firstWhere((s) => s.seatsLeft >= 2 && !s.hasDeal).slot;
      final r = await fns.createOrder(SeedIds.rohan, CheckoutRequest(slotId: slot.id, guests: 1));
      clock.advance(const Duration(minutes: 20));
      await fns.expireHolds();
      await fns.verifyPayment(r.order!, const PaymentOutcome(PaymentOutcomeKind.success));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(db.bookings.require(r.booking.id).status, BookingStatus.expired);
      final late = db.paymentIssues.where((i) => i.bookingId == r.booking.id);
      expect(late, hasLength(1));
      expect(late.single.kind, PaymentIssueKind.latePayment);
    });

    test('weekend drop: opted-in only, one deal alert a day, never at night', () async {
      final draft = WeekendDropDraft(cityId: SeedIds.mumbai, title: 'Weekend drops are live', body: 'Deals under ₹500.', deepLink: Routes.deals);
      final reach = (await admin.weekendDropReach(draft)).valueOrNull!;
      final optedIn = db.profiles.where((p) => p.homeCityId == SeedIds.mumbai && db.notificationPreferences.get(p.id)?.deals == true).toList();
      final today = fromIst(2025, 12, 11);
      final hadOne = optedIn.where(
        (p) => db.notifications.where((n) => n.userId == p.id && n.type == NotificationType.deal && !n.createdAt.isBefore(today)).isNotEmpty,
      );
      expect(reach, optedIn.length - hadOne.length, reason: 'people who already had a deal alert today are left out');
      expect(reach, greaterThan(0));

      // Turning deal alerts off takes you out.
      expect(fns.weekendDrops.audience(cityId: SeedIds.mumbai), contains(SeedIds.kabir));
      db.notificationPreferences.put(db.notificationPreferences.require(SeedIds.kabir).copyWith(deals: false));
      expect(fns.weekendDrops.audience(cityId: SeedIds.mumbai), isNot(contains(SeedIds.kabir)));
      final reachNow = optedIn.length - 1; // by Friday the one-a-day limit has reset

      final night = fromIst(2025, 12, 12, 22);
      expect((await admin.scheduleWeekendDrop(draft, night)).failureOrNull?.message, contains('9 am'));
      expect(WeekendDropRules.sendTimes(b.now).every((t) => !WeekendDropRules.isQuiet(t)), isTrue);

      final friday = fromIst(2025, 12, 12, 18);
      final d = (await admin.scheduleWeekendDrop(draft, friday)).valueOrNull!;
      expect(d.sentAt, isNull);
      await fns.tick();
      expect(db.weekendDrops.require(d.id).sentAt, isNull);
      clock.advance(friday.difference(b.now));
      await fns.tick();
      final sent = db.weekendDrops.require(d.id);
      expect(sent.recipients, reachNow);

      // A second drop the same day reaches nobody new.
      final again = (await admin.scheduleWeekendDrop(draft.copyTitle('Second'), b.now)).valueOrNull!;
      expect(again.recipients, 0);
    });

    test('ranking weights are saved, audited and used', () async {
      expect(b.rankingWeights, RankingWeights.defaults);
      expect((await admin.saveRankingWeights(RankingWeights.defaults.withValue('distance', 0.6))).failureOrNull, isNotNull);
      final w = RankingWeights.defaults.withValue('quality', 0.5).withValue('demand', 0);
      expect((await admin.saveRankingWeights(w)).failureOrNull, isNull);
      expect(b.rankingWeights, w);
      expect(db.adminAuditLog.all.any((a) => a.action == 'ranking.weights'), isTrue);
      final vm = await admin.watchHomeRanking().first;
      expect(vm.weights, w);
    });

    test('game switches and the weather excuse are admin-only and audited', () async {
      expect((await admin.setFeatureFlag(LaterGame.trivia.key, true)).failureOrNull, isNull);
      expect(db.featureFlags.get(LaterGame.trivia.key)!.enabled, isTrue);
      final slot = db.slots.all.firstWhere((s) => s.startsAt.isBefore(b.now));
      expect((await admin.excuseCancellation(slot.id, true)).failureOrNull, isNotNull, reason: 'not cancelled');
      db.slots.put(slot.copyWith(cancelledAt: slot.startsAt.subtract(const Duration(hours: 3))));
      expect((await admin.excuseCancellation(slot.id, true)).failureOrNull, isNull);
      expect(db.slots.require(slot.id).cancellationExcused, isTrue);
      expect(db.adminAuditLog.where((a) => a.action == 'flag.on' || a.action == 'cancellation.excuse'), hasLength(2));

      await signIn(b, SeedIds.rohan);
      expect((await admin.setFeatureFlag(LaterGame.trivia.key, false)).failureOrNull, isNotNull);
    });
  });

  group('admin web', () {
    const wide = Size(1440, 1000);

    testWidgets('one menu: the ten pages in order, then More, with counts', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      await h.visit(Routes.admin);
      await tester.pump(const Duration(seconds: 1));
      const order = <String>[
        'Overview',
        'Payment issues',
        'Host applications',
        'Listing reviews',
        'Bookings and users',
        'Payouts',
        'Commission and fees',
        'Quests',
        'Home and ranking',
        'Weekend drop broadcast',
        'More',
        'Offers and promo codes',
      ];
      final ys = <double>[for (final t in order) tester.getTopLeft(find.text(t).first).dy];
      for (int i = 1; i < ys.length; i++) {
        expect(ys[i], greaterThan(ys[i - 1]), reason: order[i]);
      }
      expect(find.bySemanticsLabel(RegExp(r'^Payment issues, 4$')), findsOneWidget);
      expect(find.text('Payments to verify'), findsNothing);
      expect(find.text('Friday payouts'), findsOneWidget);
      expect(find.textContaining('dispute due'), findsOneWidget);
    });

    testWidgets('Payment issues: give credits closes the issue', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      await h.visit(Routes.adminPayments);
      await tester.pump(const Duration(seconds: 1));
      final i = h.backend.db.paymentIssues.firstWhere((i) => i.kind == PaymentIssueKind.refundFailed)!;
      final give = find.text('Give ${Money.format(i.amountPaise)} credits');
      await tester.ensureVisible(give);
      await tester.tap(give);
      await tester.pump(const Duration(seconds: 1));
      expect(h.backend.db.paymentIssues.require(i.id).status, PaymentIssueStatus.resolved);
      expect(find.text('Recently closed'), findsOneWidget);
      expect(find.text('payment.captured'), findsWidgets);
    });

    testWidgets('Host applications: approve one, reject one with a reason', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      final db = h.backend.db;
      await h.visit(Routes.adminApplications);
      await tester.pump(const Duration(seconds: 1));
      HostApplication app(String name) => db.hostApplications.all.firstWhere((a) => a.businessName == name);
      expect(find.text('Dilli by Night'), findsOneWidget);
      await tester.tap(find.text('Approve').first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Approve Dilli by Night?'), findsOneWidget);
      await tester.tap(find.text('Approve').last);
      await tester.pump(const Duration(seconds: 1));
      expect(app('Dilli by Night').status, HostApplicationStatus.approved);
      expect(find.text('Dilli by Night'), findsNothing, reason: 'moves to Decided');

      // Let the message clear: it sits over the sheet's buttons.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.tap(find.text('Reject').first);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.enterText(
        find.descendant(
          of: find.ancestor(of: find.text('Reject application'), matching: find.byType(Column)).first,
          matching: find.byType(TextField),
        ),
        'Please add a sample route first.',
      );
      await tester.pump();
      await tester.ensureVisible(find.text('Reject application'));
      await tester.pump();
      await tester.tap(find.text('Reject application'));
      await tester.pump(const Duration(seconds: 1));
      expect(app('Bombay Bicycle Club rides').status, HostApplicationStatus.rejected);
      expect(app('Bombay Bicycle Club rides').adminNote, 'Please add a sample route first.');
      final audited = {for (final l in db.adminAuditLog.all) '${l.action} ${l.targetId}'};
      expect(
        audited,
        containsAll(<String>['host_application.approve ${app('Dilli by Night').id}', 'host_application.reject ${app('Bombay Bicycle Club rides').id}']),
      );
    });

    testWidgets('Payouts: Asha approves, then Farah approves and it is queued for Friday', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      await h.visit(Routes.adminPayouts);
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('second finance admin'), findsOneWidget);
      await tester.ensureVisible(find.textContaining(RegExp(r'^Approve \d+ payouts?$')));
      await tester.pump();
      await tester.tap(find.textContaining(RegExp(r'^Approve \d+ payouts?$')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Approve').last);
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('You approved this batch'), findsOneWidget);

      await tester.runAsync(() => signIn(h.backend, SeedIds.farah));
      await h.visit(Routes.admin);
      await h.visit(Routes.adminPayouts);
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Approved by Asha Menon'), findsOneWidget);
      await tester.ensureVisible(find.textContaining(RegExp(r'^Approve and send')));
      await tester.pump();
      await tester.tap(find.textContaining(RegExp(r'^Approve and send')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Approve').last);
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Approved by Asha Menon and Farah Shaikh'), findsOneWidget);
    });

    testWidgets('Passport: game switches turn a game on; areas and quests can be edited', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      await h.visit(Routes.adminQuests);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Games at launch'), findsOneWidget);
      await tester.tap(find.text(LaterGame.trivia.title));
      await tester.pump(const Duration(seconds: 1));
      expect(h.backend.db.featureFlags.get(LaterGame.trivia.key)!.enabled, isTrue);

      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }

      final db = h.backend.db;
      final kurla = db.areas.firstWhere((a) => a.slug == 'kurla')!;
      await tap(find.text('Kurla'));
      expect(find.text('Waiting for its first quest.'), findsOneWidget);
      expect(h.backend.areaIsOpen(kurla), isFalse);

      await tap(find.text('Add a quest'));
      await tester.enterText(find.byType(TextField).first, 'Mithi river walk');
      // Let the earlier message clear: it sits over the button.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tap(find.text('Save quest'));
      expect(db.areaQuests.where((q) => q.areaId == kurla.id).map((q) => q.title), contains('Mithi river walk'));
      await tester.pump(const Duration(seconds: 6));
      expect(h.backend.areaIsOpen(kurla), isTrue, reason: 'the first activity opens it');

      await tap(find.text('Open when it has an activity'));
      expect(h.backend.areaIsOpen(db.areas.require(kurla.id)), isFalse, reason: 'held back');
    });

    testWidgets('Offers: hide the deals card, set when a code runs and take it off Home', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: const Size(1280, 1600));
      final db = h.backend.db;
      await h.visit(Routes.adminPromos);
      await tester.pump(const Duration(seconds: 1));
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        expect(tester.takeException(), isNull);
      }

      expect(h.backend.dealsOnHome, isTrue);
      await tap(find.text('Last-minute deals on Home'));
      expect(h.backend.dealsOnHome, isFalse);

      final promo = db.promoCodes.all.firstWhere((p) => find.text(p.code).evaluate().isNotEmpty);
      await tap(find.text(promo.code));
      await tester.enterText(
        find.widgetWithText(TextField, 'Uses per person').evaluate().isEmpty ? find.byType(TextField).at(6) : find.widgetWithText(TextField, 'Uses per person'),
        '3',
      );
      await tap(find.text('Show in “Offers for you”'));
      await tap(find.text('Bank or card offer'));
      await tap(find.textContaining('Till ').last);
      await tap(find.text('OK'));
      await tap(find.text('Save'));
      final saved = db.promoCodes.require(promo.id);
      expect(saved.perUserLimit, 3);
      expect(saved.startsAt, promo.startsAt, reason: 'untouched');
      expect((saved.endsAt.ist.day, saved.endsAt.ist.hour, saved.endsAt.ist.minute), (promo.endsAt.ist.day, 23, 59), reason: 'works all of its last day');
      expect(h.backend.promoOnHome(promo.id), isFalse);
      expect(h.backend.isCardOffer(promo.id), isTrue);
      expect(h.backend.promoOnHome(db.promoCodes.all.firstWhere((p) => p.id != promo.id).id), isTrue);
    });

    testWidgets('Passport: easier stamps reach people who already have enough', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: wide);
      final db = h.backend.db;
      final ghatkopar = db.areas.firstWhere((a) => a.slug == 'ghatkopar')!;
      StampTier? tier() => db.userAreaStamps.get('${SeedIds.rohan}|${ghatkopar.id}')?.tier;
      // Start from higher numbers, so lowering one is what earns the stamp.
      final rules = db.appConfig.require('passport_rules');
      db.appConfig.put(rules.copyWith(value: <String, dynamic>{...rules.value as Map<String, dynamic>, 'bronze_at': 3, 'silver_at': 6}));
      db.userAreaStamps.put(db.userAreaStamps.require('${SeedIds.rohan}|${ghatkopar.id}').copyWith(tier: StampTier.bronze));
      expect(tier(), StampTier.bronze, reason: '4 done');
      await h.visit(Routes.adminQuests);
      await tester.pump(const Duration(seconds: 1));
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump(const Duration(seconds: 1));
      }

      await tap(find.bySemanticsLabel('Silver after, one fewer'));
      await tap(find.bySemanticsLabel('Silver after, one fewer'));
      expect(find.text('Silver after 4 quests'), findsOneWidget);
      await tap(find.text('Save numbers'));
      await tap(find.text('Change it'));
      expect((db.appConfig.require('passport_rules').value as Map)['silver_at'], 4);
      expect(tier(), StampTier.silver);

      await tap(find.bySemanticsLabel('Silver after, one fewer'));
      await tap(find.text('Save numbers'));
      await tap(find.text('Change it'));
      expect((db.appConfig.require('passport_rules').value as Map)['silver_at'], 4, reason: 'silver can’t equal bronze');
    });
  });
}

extension on WeekendDropDraft {
  WeekendDropDraft copyTitle(String t) =>
      WeekendDropDraft(cityId: cityId, title: t, body: body, deepLink: deepLink, categoryIds: categoryIds, skipRecentBookers: skipRecentBookers);
}
