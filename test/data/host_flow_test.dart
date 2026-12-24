import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_host_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/booking_repository.dart';
import 'package:elsewhrr/data/repositories/experience_repository.dart';
import 'package:elsewhrr/data/repositories/host_repository.dart';
import 'package:elsewhrr/data/repositories/payment_gateway.dart';
import 'package:elsewhrr/domain/discovery/rain_plan.dart';
import 'package:elsewhrr/domain/hosts/onboarding_steps.dart';
import 'package:elsewhrr/domain/travel/meeting_spot.dart';
import 'package:elsewhrr/domain/travel/stations.dart';
import 'package:elsewhrr/features/common/trip.dart';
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
    Future<Booking> bookWith({int hours = 24, bool cancel = true, bool move = true}) async {
      final e = listing('koli-village-sunrise-walk');
      db.experiences.put(e.copyWith(cancellationHours: hours, allowCancellation: cancel, allowDateChange: move));
      return book(koliSlot(after: const Duration(hours: 26)));
    }

    void goTo(Booking x, {required Duration before}) => clock.advance(db.slots.require(x.slotId).startsAt.difference(clock.now()) - before);
    Matcher closed() => throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'cancel_closed'));

    test('until the time passes there is a full refund, and after it no cancelling', () async {
      final booked = await bookWith();
      goTo(booked, before: const Duration(hours: 23, minutes: 59));
      await expectLater(fns.cancelBooking(SeedIds.rohan, booked.id), closed());
      expect(db.bookings.require(booked.id).status, BookingStatus.confirmed);
      expect(refunded(booked.id), 0);
      expect(payout(booked.id).amountPaise, booked.hostSharePaise);
      expect(fns.changeDate.options(db.bookings.require(booked.id)), isEmpty);
    });

    test('a host who doesn’t allow it: no cancelling and no fewer guests, however early', () async {
      final booked = await bookWith(cancel: false);
      await expectLater(fns.cancelBooking(SeedIds.rohan, booked.id), closed());
      if (booked.guests > 1) await expectLater(fns.cancelBooking(SeedIds.rohan, booked.id, newGuests: 1), closed());
      expect(fns.changeDate.options(booked), isNotEmpty, reason: 'moving is a separate choice');
    });

    test('a host who doesn’t allow date changes: nothing to pick, but cancelling works', () async {
      final booked = await bookWith(move: false);
      expect(fns.changeDate.options(booked), isEmpty);
      expect((await fns.cancelBooking(SeedIds.rohan, booked.id)).refundPercent, 100);
    });

    test('seats that were never confirmed can be given up, and whoever paid gets it all back', () async {
      final booked = await bookWith(cancel: false);
      db.bookings.put(booked.copyWith(status: BookingStatus.awaitingFriends));
      expect((await fns.cancelBooking(SeedIds.rohan, booked.id)).totalPaise, booked.totalPaise);
    });

    test('deleting an account ends the booking without a refund, and the host is paid', () async {
      final booked = await bookWith(cancel: false);
      final q = await fns.cancelBooking(SeedIds.rohan, booked.id, always: true);
      expect(q.totalPaise, 0);
      expect(db.bookings.require(booked.id).status, BookingStatus.cancelledByUser);
      expect(payout(booked.id).amountPaise, booked.hostSharePaise);
    });

    test('a booking keeps the rule it was made with', () async {
      final booked = await bookWith();
      db.experiences.put(listing('koli-village-sunrise-walk').copyWith(cancellationHours: 168, allowCancellation: false));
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
    ListingDraft edit(
      ListingDraft d, {
      String? title,
      int? step,
      List<String>? photos,
      String? description,
      String? summary,
      String? meeting,
      Spot? spot,
      String? rain,
    }) => ListingDraft(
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
      meetingSpot: spot ?? d.meetingSpot,
      cancellationHours: d.cancellationHours,
      allowCancellation: d.allowCancellation,
      allowDateChange: d.allowDateChange,
      beginnerFriendly: d.beginnerFriendly,
      goodForSolo: d.goodForSolo,
      safetyNotes: d.safetyNotes,
      soloSafetyNotes: d.soloSafetyNotes,
      rainPlan: rain ?? d.rainPlan,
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

    test('a new listing needs its exact spot, and only that spot is used', () async {
      final blank = (await hosts.draftFor(null)).valueOrNull!;
      expect(blank.meetingSpot, isNull);
      final words = edit(
        blank,
        title: 'Worli sunset sketching',
        meeting: 'Worli Sea Face gate',
        summary: 'Sketch the Sea Link at sunset.',
        description: 'We sit on the sea wall and sketch the bridge and the boats as the light changes.',
        photos: <String>[for (var i = 0; i < 5; i++) 'file:///$i.jpg'],
      );
      final saved = (await hosts.saveDraft(words)).valueOrNull!;
      final city = db.cities.require(saved.cityId);
      expect((await hosts.draftFor(saved.id)).valueOrNull!.meetingSpot, isNull, reason: 'the city centre is not a spot');
      expect(directionsUrl(saved, city).queryParameters['destination'], 'Worli Sea Face gate, ${city.name}');

      final rainy = edit(words, rain: RainPlan.refund);
      expect((await hosts.submit(rainy)).failureOrNull?.message, contains('exact meeting spot'));
      expect((await hosts.submit(edit(rainy, spot: (lat: 72.81654, lng: 19.02371)))).failureOrNull?.message, contains('km from'), reason: 'swapped numbers');
      final r = (await hosts.submit(edit(rainy, spot: (lat: 19.02371, lng: 72.81654)))).valueOrNull!;
      final e = db.experiences.require(r.experience.id);
      expect((e.meetingLat, e.meetingLng), (19.02371, 72.81654));
      expect(directionsUrl(e, city).queryParameters['destination'], '19.02371,72.81654');
    });

    test('near a station never finds a listing without a spot', () async {
      final e = listing('koli-village-sunrise-walk');
      final city = db.cities.require(e.cityId);
      final station = MumbaiTrains.of(city.slug).first;
      // Even when the city centre itself is at a station.
      db.cities.put(city.copyWith(lat: station.lat, lng: station.lng));
      final search = MockExperienceRepository(b, fns);
      Future<bool> found() async => (await search.search(ExperienceQuery(cityId: city.id, nearStation: true))).valueOrNull!.any((c) => c.experience.id == e.id);
      db.experiences.put(e.copyWith(meetingLat: station.lat, meetingLng: station.lng));
      expect(await found(), isFalse);
      db.experiences.put(e.copyWith(meetingLat: station.lat + 0.001, meetingLng: station.lng));
      expect(await found(), isTrue);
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
