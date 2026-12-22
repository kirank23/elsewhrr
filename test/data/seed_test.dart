import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/squad_facts.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/domain/commission/commission_resolver.dart';
import 'package:elsewhrr/domain/credits/credit_allocator.dart';
import 'package:elsewhrr/domain/gamification/squad_rules.dart';
import 'package:elsewhrr/domain/gamification/streak_rules.dart';
import 'package:elsewhrr/domain/hosts/star_host_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  late MockBackend b;
  late MockDatabase db;
  final rohan = SeedIds.rohan;

  setUpAll(() async {
    final (backend, _, _) = await testBackend();
    b = backend;
    db = b.db;
  });

  test('catalogue sizes', () {
    expect(db.cities.count, 6);
    expect(db.categories.count, 9, reason: 'Dance & Fitness is the ninth');
    expect(db.hosts.count, 14);
    expect(db.experiences.count, 57);
    final byStatus = <ExperienceStatus, int>{};
    for (final e in db.experiences.all) {
      byStatus[e.status] = (byStatus[e.status] ?? 0) + 1;
    }
    expect(byStatus[ExperienceStatus.live], 48);
    expect(byStatus[ExperienceStatus.inReview], 2);
    expect(byStatus[ExperienceStatus.changesRequested], 2);
    expect(byStatus[ExperienceStatus.draft], 2);
    expect(byStatus[ExperienceStatus.paused], 2);
    expect(byStatus[ExperienceStatus.rejected], 1);
    final mumbai = db.experiences.where((e) => e.cityId == SeedIds.mumbai).length;
    expect(mumbai, 31);
    expect(db.reviews.count, greaterThanOrEqualTo(150));
    expect(db.faqArticles.count, 31);
    expect(db.legalDocuments.where((d) => d.version == 1).length, 4);
  });

  test('Koli walk deal tomorrow 6 am: ₹899 → ₹629, 5 left', () {
    final koli = db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
    expect(koli.pricePaise, 89900);
    final tomorrow = b.now.ist.add(const Duration(days: 1));
    final slot = db.slots.firstWhere((s) => s.experienceId == koli.id && s.startsAt == fromIst(tomorrow.year, tomorrow.month, tomorrow.day, 6))!;
    final vm = b.slotVm(slot);
    expect(vm.deal, isNotNull);
    expect(vm.deal!.percentOff, 30);
    expect(vm.deal!.dealPricePaise, 62900);
    expect(vm.seatsLeft, 5);
  });

  test('6 active deals within 72 hours', () {
    final active = db.slotDiscounts.where((d) {
      final s = db.slots.require(d.slotId);
      return b.activeDeal(d.slotId) != null && s.startsAt.difference(b.now) <= const Duration(hours: 72);
    });
    expect(active.length, 6);
  });

  test('Rohan: level 3, 2 gold stamps, 7 completed, credits, referral code', () {
    final p = db.profiles.require(rohan);
    expect(p.levelId, 3);
    expect(db.levels.get('3')!.name, 'Explorer');
    expect(p.referralCode, 'ROHAN200');
    expect(db.userAreaStamps.where((u) => u.userId == rohan && u.tier == StampTier.gold).length, 2);
    expect(b.completedBookingsOf(rohan).length, 7);
    final ledger = b.ledgerOf(rohan);
    expect(CreditAllocator.balance(ledger, b.now), 60000);
    expect(CreditAllocator.expiringSoon(ledger, b.now, const Duration(days: 10)), 20000);
    final s = db.streaks.require(rohan);
    expect(
      StreakRules.displayMonths(
        StreakState(currentMonths: s.currentMonths, bestMonths: s.bestMonths, lastMonth: s.lastMonth, freezesLeft: s.freezesLeft),
        b.now,
      ),
      5,
    );
  });

  test('Rohan: friends, requests', () {
    final friends = db.friendships.where((f) => f.userA == rohan || f.userB == rohan).length;
    expect(friends, 3);
    expect(db.friendRequests.where((r) => r.toUserId == rohan && r.status == FriendRequestStatus.pending).length, 2);
  });

  test('Rohan: Koli split ×4 with MONSOON20, Aditi paid', () {
    final koli = db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
    final booking = db.bookings.firstWhere((x) => x.userId == rohan && x.experienceId == koli.id && x.status == BookingStatus.awaitingFriends)!;
    expect(booking.guests, 4);
    expect(booking.isSplit, isTrue);
    expect(db.promoCodes.require(booking.promoCodeId!).code, 'MONSOON20');
    expect(booking.totalPaise, 287700);
    final shares = db.paymentShares.where((s) => s.bookingId == booking.id);
    expect(shares.length, 4);
    final paid = shares.where((s) => s.status == ShareStatus.paid).map((s) => s.payerName.split(' ').first).toSet();
    expect(paid, containsAll(<String>['Rohan', 'Aditi']));
    expect(shares.where((s) => s.status == ShareStatus.pending).length, 2);
    expect(shares.fold<int>(0, (a, s) => a + s.amountPaise), booking.totalPaise);
  });

  test('Rohan: NYE ×3, 2 friends to pay, hold in 1h20m', () {
    final nye = db.bookings.firstWhere((x) => x.userId == rohan && x.guests == 3 && x.isSplit && x.status == BookingStatus.awaitingFriends)!;
    expect(nye.holdExpiresAt!.difference(b.now), const Duration(hours: 1, minutes: 20));
    expect(db.paymentShares.where((s) => s.bookingId == nye.id && s.status == ShareStatus.pending).length, 2);
  });

  test('Passport: 24 Mumbai areas and 7 in Pune, 8 with real quests; squad 2/3', () {
    final mumbai = db.cities.firstWhere((c) => c.slug == 'mumbai')!;
    expect(db.areas.where((a) => a.cityId == mumbai.id), hasLength(24));
    expect(db.areas.all, hasLength(31));
    expect(db.areas.where((a) => db.areaQuests.where((q) => q.areaId == a.id && q.isLive).isNotEmpty), hasLength(8));
    expect(db.areaQuests.where((q) => q.isLive), hasLength(27));
    expect(SquadRules.progress(squadTogether(db, rohan)), 2);
  });

  test('Ravi is at 82% of Star Host criteria and not a Star Host', () {
    final ravi = db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;
    expect(ravi.isStarHost, isFalse);
    expect(ravi.ratingAvg, 4.9);
    final c = StarHostRules.criteria(
      ratingAvg: ravi.ratingAvg,
      cancellationRateBps: ravi.cancellationRateBps,
      replyMinutesAvg: ravi.responseMinutesAvg!,
      guestsHosted: ravi.guestsHosted,
    );
    expect((StarHostRules.overall(c) * 100).round(), 82);
  });

  test('Commission: default 18% now, 19% scheduled in 30 days', () {
    final ravi = db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;
    final now = CommissionResolver.resolve(rules: db.commissionRules.all, hostId: ravi.id, isStarHost: false, categoryId: 'walks', isDeal: false, at: b.now)!;
    expect(now.rateBps, 1800);
    final later = CommissionResolver.resolve(
      rules: db.commissionRules.all,
      hostId: ravi.id,
      isStarHost: false,
      categoryId: 'walks',
      isDeal: false,
      at: b.now.add(const Duration(days: 31)),
    )!;
    expect(later.rateBps, 1900);
    expect(db.commissionNotices.count, greaterThan(0));
  });

  test('Content counts', () {
    expect(db.notifications.where((n) => n.userId == rohan).length, 19);
    expect(db.supportTickets.count, 3);
    expect(db.supportTickets.where((t) => t.priority == TicketPriority.safety).length, 1);
    expect(db.hostApplications.where((a) => a.status == HostApplicationStatus.submitted || a.status == HostApplicationStatus.trialScheduled).length, 2);
  });

  test('nothing was booked or paid in the future', () {
    expect(db.bookings.where((x) => x.createdAt.isAfter(b.now)), isEmpty);
    expect(db.payments.where((x) => x.createdAt.isAfter(b.now)), isEmpty);
  });

  test('slot seat counts match bookings', () {
    for (final s in db.slots.all) {
      final booked = db.bookings
          .where((x) => x.slotId == s.id && (x.status == BookingStatus.confirmed || x.status == BookingStatus.completed))
          .fold<int>(0, (a, x) => a + x.guests);
      final held = db.bookings
          .where((x) => x.slotId == s.id && (x.status == BookingStatus.pendingPayment || x.status == BookingStatus.awaitingFriends))
          .fold<int>(0, (a, x) => a + x.guests);
      expect(s.seatsBooked, greaterThanOrEqualTo(booked), reason: 'slot ${s.id}');
      expect(s.seatsHeld, held, reason: 'held on slot ${s.id}');
      expect(s.seatsBooked + s.seatsHeld, lessThanOrEqualTo(s.capacity), reason: 'capacity on slot ${s.id}');
    }
  });
}
