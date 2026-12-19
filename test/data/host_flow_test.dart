import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_host_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/booking_repository.dart';
import 'package:elsewhrr/data/repositories/host_repository.dart';
import 'package:elsewhrr/data/repositories/payment_gateway.dart';
import 'package:elsewhrr/domain/hosts/onboarding_steps.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  late MockBackend b;
  late MockFunctions fns;
  late FixedClock clock;
  late MockDatabase db;
  late MockHostRepository hosts;

  setUp(() async {
    final (backend, f, c) = await testBackend();
    b = backend;
    fns = f..verifyPayment.capturedDelay = Duration.zero;
    clock = c;
    db = b.db;
    hosts = MockHostRepository(b, fns);
  });

  Experience listing(String slug) => db.experiences.firstWhere((e) => e.slug == slug)!;
  Host ravi() => db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;

  Slot koliSlot({Duration after = Duration.zero}) => b
      .upcomingSlots(listing('koli-village-sunrise-walk').id)
      .firstWhere((s) => !s.hasDeal && s.seatsLeft >= 4 && s.slot.startsAt.isAfter(b.now.add(after)))
      .slot;

  Future<Booking> book(Slot slot, {int guests = 2}) async {
    await signIn(b, SeedIds.rohan);
    final r = await fns.createOrder(SeedIds.rohan, CheckoutRequest(slotId: slot.id, guests: guests));
    await fns.verifyPayment(r.order!, const PaymentOutcome(PaymentOutcomeKind.success));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return db.bookings.require(r.booking.id);
  }

  int refunded(String bookingId) => db.refunds.where((r) => r.bookingId == bookingId).fold<int>(0, (a, r) => a + r.amountPaise + r.creditsReturnedPaise);
  Payout payout(String bookingId) => db.payouts.firstWhere((p) => p.bookingId == bookingId)!;

  test('New counts from the first approval, not from the draft or a later edit', () async {
    final review = db.listingReviews.firstWhere(
      (r) => r.status == ListingReviewStatus.pending && db.experiences.require(r.experienceId).liveVersionId == null,
    )!;
    final id = review.experienceId;
    Experience now() => db.experiences.require(id);
    final longAgo = b.now.subtract(const Duration(days: 90));
    db.experiences.put(now().copyWith(createdAt: longAgo));
    final v = db.experienceVersions.require(review.versionId);
    db.experienceVersions.put(v.copyWith(snapshot: <String, dynamic>{...v.snapshot, 'created_at': longAgo.toIso8601String()}));
    expect(b.cardVm(now()).isNew, isFalse);

    await signIn(b, SeedIds.asha);
    await fns.adminReviewListing(review.id, ListingReviewStatus.approved);
    expect(b.cardVm(now()).isNew, isTrue);
    // The same while an edit waits for review.
    expect(b.cardVm(b.visibleExperience(now().copyWith(status: ExperienceStatus.inReview))!).isNew, isTrue);

    clock.advance(const Duration(days: 31));
    expect(b.cardVm(now()).isNew, isFalse);
    // Approving an edit doesn't make it new again.
    db.listingReviews.put(review.copyWith(id: 'edit', status: ListingReviewStatus.pending));
    await fns.adminReviewListing('edit', ListingReviewStatus.approved);
    expect(b.cardVm(now()).isNew, isFalse);
  });

  group('cancellation rules', () {
    Future<Booking> bookWith(int hours, int percent) async {
      final e = listing('koli-village-sunrise-walk');
      db.experiences.put(e.copyWith(cancellationHours: hours, lateRefundPercent: percent));
      return book(koliSlot(after: const Duration(hours: 26)));
    }

    test('Moderate: half back inside 3 days, and the host is paid for the other half', () async {
      final booked = await bookWith(72, 50);
      clock.advance(db.slots.require(booked.slotId).startsAt.difference(clock.now()) - const Duration(hours: 20));
      final q = await fns.cancelBooking(SeedIds.rohan, booked.id);
      expect(q.refundPercent, 50);
      expect(refunded(booked.id), booked.totalPaise ~/ 2);
      final kept = db.bookings.require(booked.id);
      expect(kept.hostSharePaise, greaterThan(0));
      expect(kept.hostSharePaise, lessThan(booked.hostSharePaise));
      expect(payout(booked.id).amountPaise, kept.hostSharePaise);
      expect(payout(booked.id).status, isNot(PayoutStatus.reversed));
    });

    test('Strict: nothing back inside 7 days, and the host keeps their share', () async {
      final booked = await bookWith(168, 0);
      clock.advance(db.slots.require(booked.slotId).startsAt.difference(clock.now()) - const Duration(hours: 20));
      await fns.cancelBooking(SeedIds.rohan, booked.id);
      expect(refunded(booked.id), 0);
      expect(payout(booked.id).amountPaise, booked.hostSharePaise);
    });

    test('a booking keeps the rule it was made with', () async {
      final booked = await bookWith(24, 0);
      db.experiences.put(listing('koli-village-sunrise-walk').copyWith(cancellationHours: 168));
      final q = await fns.cancelBooking(SeedIds.rohan, booked.id);
      expect(q.refundPercent, 100);
      expect(refunded(booked.id), booked.totalPaise);
    });
  });

  group('a host cancels a session', () {
    late Booking booked;
    late Slot from;
    late Slot to;

    setUp(() async {
      from = koliSlot();
      booked = await book(from);
      await signIn(b, SeedIds.ravi, hostMode: true);
      final p = (await hosts.cancelPreview(from.id)).valueOrNull!;
      expect(p.refundPaise, greaterThanOrEqualTo(booked.totalPaise));
      // Far enough away that guests get the full 24 hours to answer.
      to = p.otherDates.last;
    });

    test('without another date: full refund, credit and no payout', () async {
      final r = await hosts.cancelSession(from.id, 'I’m unwell');
      expect(r.valueOrNull, greaterThanOrEqualTo(2));
      expect(db.bookings.require(booked.id).status, BookingStatus.cancelledByHost);
      expect(refunded(booked.id), booked.totalPaise);
      expect(payout(booked.id).status, PayoutStatus.reversed);
      expect(db.slots.require(from.id).status, SlotStatus.cancelled);
    });

    test('offer taken: the booking moves for free', () async {
      final before = db.slots.require(to.id);
      await hosts.cancelSession(from.id, 'I’m unwell', offerSlotId: to.id);
      expect(b.bookingVm(db.bookings.require(booked.id)).offer!.slot.id, to.id);
      expect(db.slots.require(to.id).seatsHeld, greaterThan(before.seatsHeld));
      await signIn(b, SeedIds.rohan);
      fns.changeDate.acceptOffer(db.bookings.require(booked.id));
      final moved = db.bookings.require(booked.id);
      expect(moved.slotId, to.id);
      expect(moved.status, BookingStatus.confirmed);
      expect(refunded(booked.id), 0);
      expect(b.bookingVm(moved).offer, isNull);
    });

    test('offer refused, or not answered in 24 hours: full refund', () async {
      await hosts.cancelSession(from.id, 'I’m unwell', offerSlotId: to.id);
      clock.advance(const Duration(hours: 23));
      await fns.tick();
      expect(db.bookings.require(booked.id).status, BookingStatus.confirmed);
      clock.advance(const Duration(hours: 1, minutes: 1));
      await fns.tick();
      expect(db.bookings.require(booked.id).status, BookingStatus.cancelledByHost);
      expect(refunded(booked.id), booked.totalPaise);
      expect(b.bookingVm(db.bookings.require(booked.id)).offer, isNull);
    });
  });

  group('listings', () {
    ListingDraft edit(ListingDraft d, {String? title, int? step, List<String>? photos, String? description, String? summary, String? meeting}) => ListingDraft(
      experienceId: d.experienceId,
      title: title ?? d.title,
      summary: summary ?? d.summary,
      description: description ?? d.description,
      categoryId: d.categoryId,
      cityId: d.cityId,
      neighbourhoodId: d.neighbourhoodId,
      inclusions: d.inclusions,
      whatToBring: d.whatToBring,
      tags: d.tags,
      durationMinutes: d.durationMinutes,
      difficulty: d.difficulty,
      minAge: d.minAge,
      maxGroupSize: d.maxGroupSize,
      pricePaise: d.pricePaise,
      meetingPointName: meeting ?? d.meetingPointName,
      cancellationHours: d.cancellationHours,
      lateRefundPercent: d.lateRefundPercent,
      beginnerFriendly: d.beginnerFriendly,
      goodForSolo: d.goodForSolo,
      safetyNotes: d.safetyNotes,
      soloSafetyNotes: d.soloSafetyNotes,
      rainPlan: d.rainPlan,
      photoUrls: photos ?? d.photoUrls,
      draftStep: step ?? d.draftStep,
      status: d.status,
      hasLiveVersion: d.hasLiveVersion,
    );

    setUp(() => signIn(b, SeedIds.ravi, hostMode: true));

    test('a draft remembers its step, its words and its photos', () async {
      final blank = (await hosts.draftFor(null)).valueOrNull!;
      final saved = (await hosts.saveDraft(
        edit(blank, title: 'Worli sunset sketching', meeting: 'Worli Sea Face gate', step: 3, photos: <String>['file:///a.jpg', 'file:///b.jpg']),
      )).valueOrNull!;
      final back = (await hosts.draftFor(saved.id)).valueOrNull!;
      expect(back.draftStep, 3);
      expect(back.title, 'Worli sunset sketching');
      expect(back.photoUrls, <String>['file:///a.jpg', 'file:///b.jpg']);
      expect(db.experiences.require(saved.id).status, ExperienceStatus.draft);
    });

    test('a big edit to a live listing is reviewed while guests see the old one', () async {
      final live = listing('koli-village-sunrise-walk');
      final d = (await hosts.draftFor(live.id)).valueOrNull!;
      final r = (await hosts.submit(edit(d, meeting: 'A different gate altogether'))).valueOrNull!;
      expect(r.liveNow, isFalse);
      expect(b.visibleExperience(listing('koli-village-sunrise-walk'))!.meetingPointName, live.meetingPointName);
      expect((await hosts.draftFor(live.id)).valueOrNull!.hasLiveVersion, isTrue);
    });

    test('pause, resume and delete', () async {
      final live = listing('koli-village-sunrise-walk');
      expect((await hosts.setPaused(live.id, paused: true)).failureOrNull, isNull);
      expect(listing('koli-village-sunrise-walk').status, ExperienceStatus.paused);
      await hosts.setPaused(live.id, paused: false);
      expect(listing('koli-village-sunrise-walk').status, ExperienceStatus.live);
      final draft = listing('worli-fort-heritage-walk');
      expect((await hosts.deleteDraft(draft.id)).failureOrNull, isNull);
      expect(db.experiences.get(draft.id), isNull);
      expect((await hosts.deleteDraft(live.id)).failureOrNull, isNotNull, reason: 'only drafts can be deleted');
    });
  });

  test('no payout until Razorpay has verified the host', () async {
    await signIn(b, SeedIds.ravi, hostMode: true);
    await hosts.payoutSetupReturned(VendorType.individual, HostPayoutStatus.pending);
    expect(ravi().onboardingSteps[OnboardingSteps.payout], isFalse);
    clock.advance(const Duration(days: 9));
    int paid() => db.payouts.where((p) => p.hostId == ravi().id && p.status == PayoutStatus.paid).length;
    final before = paid();
    await fns.tick();
    expect(paid(), before);
    await hosts.payoutSetupReturned(VendorType.individual, HostPayoutStatus.active);
    await fns.tick();
    expect(paid(), before, reason: 'and two finance admins have approved');
    final admin = MockAdminRepository(b, fns);
    await signIn(b, SeedIds.asha);
    expect((await admin.approvePayoutBatch()).valueOrNull, 0);
    expect(paid(), before);
    await signIn(b, SeedIds.farah);
    expect((await admin.approvePayoutBatch()).valueOrNull, greaterThan(0));
    expect(paid(), greaterThan(before));
  });

  test('a reply can be changed for 48 hours, then it is final', () async {
    await signIn(b, SeedIds.ravi, hostMode: true);
    final reviews = MockReviewRepository(b, fns);
    final r = (await hosts.watchReviews().first).reviews.firstWhere((r) => r.vm.review.hostReply == null).vm.review;
    expect((await reviews.reply(r.id, 'Thank you!')).failureOrNull, isNull);
    clock.advance(const Duration(hours: 47));
    expect((await reviews.reply(r.id, 'Thank you, come again!')).failureOrNull, isNull);
    clock.advance(const Duration(hours: 1));
    expect((await reviews.reply(r.id, 'Too late')).failureOrNull, isNotNull);
    expect(db.reviews.require(r.id).hostReply, 'Thank you, come again!');
  });
}
