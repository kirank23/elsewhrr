import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/paging.dart';
import '../../../core/result.dart';
import '../../../domain/commission/commission_resolver.dart';
import '../../../domain/deals/deal_rules.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../../domain/hosts/onboarding_steps.dart';
import '../../../domain/hosts/star_host_rules.dart';
import '../../../domain/commission/host_link.dart';
import '../../../domain/pricing/pricing_engine.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../../domain/travel/meeting_spot.dart';
import '../../../domain/trip_reminder.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/commission_repository.dart';
import '../../repositories/host_repository.dart';
import '../../repositories/listing_review_repository.dart';
import '../functions/platform_functions.dart';
import '../functions/refund_writer.dart';
import '../mock_ai.dart';
import '../mock_database.dart';
import 'mock_repo.dart';

/// Shared host helpers.
mixin _HostHelpers on MockRepo {
  Host get host {
    final h = backend.myHost;
    if (h == null) throw const AppFailure.unauthorized('Switch to a host account first.');
    return h;
  }

  Experience ownExperience(String id) {
    final e = db.experiences.get(id);
    if (e == null || e.hostId != host.id) throw const AppFailure.notFound('That listing isn’t yours.');
    return e;
  }

  /// The host's main category (most listings), for "your rate" displays.
  String mainCategory(Host h) {
    final counts = <String, int>{};
    for (final e in db.experiences.where((e) => e.hostId == h.id)) {
      counts[e.categoryId] = (counts[e.categoryId] ?? 0) + 1;
    }
    if (counts.isEmpty) return 'walks';
    return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  ResolvedCommission resolveFor(Host h, {String? categoryId, bool isDeal = false, DateTime? at}) =>
      CommissionResolver.resolve(
        rules: db.commissionRules.all,
        hostId: h.id,
        isStarHost: h.isStarHost,
        categoryId: categoryId ?? mainCategory(h),
        isDeal: isDeal,
        at: at ?? now,
      ) ??
      (throw const AppFailure.server('No commission rule is active.'));
}

// --------------------------------------------------------------------- host

class MockHostRepository extends MockRepo with _HostHelpers implements HostRepository {
  MockHostRepository(super.backend, super.fns, {this.ai = const MockAi()});

  final MockAi ai;

  static const Set<String> _bookingTables = <String>{
    Tables.bookings,
    Tables.bookingGuests,
    Tables.slots,
    Tables.slotDiscounts,
    Tables.payouts,
    Tables.reviews,
    Tables.greatGuestAwards,
  };

  @override
  Stream<Host?> watchMyHost() => watch(<String>{Tables.hosts}, () => backend.myHost);

  bool _activeBooking(Booking b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.completed;

  (DateTime, DateTime) _thisMonth() {
    final ist = now.ist;
    final start = fromIst(ist.year, ist.month, 1);
    final end = ist.month == 12 ? fromIst(ist.year + 1, 1, 1) : fromIst(ist.year, ist.month + 1, 1);
    return (start, end);
  }

  List<SlotVm> _emptySeatSlots(Host h) {
    final out = <SlotVm>[];
    for (final e in db.experiences.where((e) => e.hostId == h.id && e.status == ExperienceStatus.live)) {
      for (final s in backend.upcomingSlots(e.id)) {
        if (s.slot.startsAt.difference(now) > Duration(hours: backend.configInt('deal_window_hours', 72))) break;
        if (!s.isFull && !s.hasDeal && s.seatsLeft >= 2) out.add(s);
      }
    }
    out.sort((a, b) => a.slot.startsAt.compareTo(b.slot.startsAt));
    return out;
  }

  HostDashboardVm? _dashboard() {
    final h = backend.myHost;
    if (h == null) return null;
    final (from, to) = _thisMonth();
    final bookings = db.bookings.where((b) => b.hostId == h.id && _activeBooking(b));
    // Earned means the session has run. Upcoming bookings can still be cancelled.
    final month = bookings.where((b) {
      final s = db.slots.require(b.slotId);
      return !s.startsAt.isBefore(from) && s.startsAt.isBefore(to) && !s.endsAt.isAfter(now);
    });
    final payouts = db.payouts.where((p) => p.hostId == h.id);
    final scheduled = payouts.where((p) => p.status == PayoutStatus.scheduled).toList()..sort((a, b) => a.releaseAt.compareTo(b.releaseAt));
    final nextAt = scheduled.isEmpty ? null : scheduled.first.releaseAt;
    final nextSum = scheduled
        .where((p) => p.releaseAt.ist.day == nextAt?.ist.day && p.releaseAt.ist.month == nextAt?.ist.month)
        .fold<int>(0, (a, p) => a + p.amountPaise);
    final upcoming =
        db.slots
            .where((s) => db.experiences.get(s.experienceId)?.hostId == h.id && s.endsAt.isAfter(now) && s.status != SlotStatus.cancelled && s.seatsBooked > 0)
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final next = upcoming.isEmpty ? null : upcoming.first;
    final reviews = db.reviews.where((r) => db.experiences.get(r.experienceId)?.hostId == h.id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return HostDashboardVm(
      host: h,
      earningsThisMonthPaise: month.fold<int>(0, (a, b) => a + b.hostSharePaise),
      commissionThisMonthPaise: month.fold<int>(0, (a, b) => a + b.earnedCommissionPaise),
      nextPayoutPaise: nextSum,
      nextPayoutAt: nextAt,
      onHoldPaise: payouts.where((p) => p.status == PayoutStatus.onHold).fold<int>(0, (a, p) => a + p.amountPaise),
      currentRateBps: resolveFor(h).rateBps,
      nextSession: next,
      nextSessionExperience: next == null ? null : db.experiences.get(next.experienceId),
      nextSessionGuests: next == null
          ? const <BookingGuest>[]
          : <BookingGuest>[
              for (final b in db.bookings.where((b) => b.slotId == next.id && _activeBooking(b)))
                ...db.bookingGuests.where((g) => g.bookingId == b.id && g.status != GuestStatus.cancelled),
            ],
      emptySeatSlots: _emptySeatSlots(h),
      latestReview: reviews.isEmpty ? null : backend.reviewVm(reviews.first),
    );
  }

  @override
  Stream<HostDashboardVm?> watchDashboard() => watch(<String>{..._bookingTables, Tables.hosts, Tables.commissionRules}, _dashboard);

  String _statusLabel(Experience e, ListingReview? pending) => switch (e.status) {
    ExperienceStatus.live => 'Live',
    ExperienceStatus.draft => 'Draft',
    ExperienceStatus.inReview => switch (pending?.level) {
      ReviewLevel.full => 'In review · usually 2–5 days',
      _ => e.liveVersionId != null ? 'Edit in review · old version live' : 'In review · usually under 12 hours',
    },
    ExperienceStatus.changesRequested => 'Changes requested',
    ExperienceStatus.paused => 'Paused',
    ExperienceStatus.rejected => 'Not approved',
    ExperienceStatus.archived => 'Archived',
  };

  @override
  Stream<HostLinkVm> watchHostLink() => watch(<String>{Tables.bookings, Tables.hosts, Tables.appConfig}, () {
    final h = backend.myHost;
    final mine = db.bookings.where((b) => b.hostId == h?.id && b.viaHostLink && _activeBooking(b));
    return HostLinkVm(
      on: backend.hostLinksOn,
      bookings: mine.length,
      savedPaise: mine.fold<int>(0, (a, b) => a + b.hostSharePaise - PricingEngine.hostShare(b.commissionBasePaise, backend.commissionGivenUp(b))),
    );
  });

  @override
  Stream<List<ListingVm>> watchListings() => watch(<String>{Tables.experiences, Tables.listingReviews, Tables.slots}, () {
    final h = backend.myHost;
    if (h == null) return const <ListingVm>[];
    final weekEnd = now.add(const Duration(days: 7));
    const order = <ExperienceStatus>[
      ExperienceStatus.live,
      ExperienceStatus.changesRequested,
      ExperienceStatus.inReview,
      ExperienceStatus.draft,
      ExperienceStatus.paused,
      ExperienceStatus.rejected,
      ExperienceStatus.archived,
    ];
    int rank(Experience e) => order.indexOf(e.status);
    return (db.experiences.where((e) => e.hostId == h.id).toList()
          ..sort((a, b) => rank(a) != rank(b) ? rank(a).compareTo(rank(b)) : b.updatedAt.compareTo(a.updatedAt)))
        .map((e) {
          final pending = db.listingReviews.firstWhere(
            (r) => r.experienceId == e.id && (r.status == ListingReviewStatus.pending || r.status == ListingReviewStatus.changesRequested),
          );
          final slots = backend.upcomingSlots(e.id);
          return ListingVm(
            experience: e,
            statusLabel: _statusLabel(e, pending),
            coverImage: backend.coverImage(e.id),
            pendingReview: pending,
            upcomingSlots: slots.length,
            seatsBookedNext7Days: slots.where((s) => s.slot.startsAt.isBefore(weekEnd)).fold<int>(0, (a, s) => a + s.slot.seatsBooked),
            nextSlotAt: slots.firstOrNull?.slot.startsAt,
            submittedAt: pending?.submittedAt,
            reviewedAt: pending?.decidedAt,
          );
        })
        .toList();
  });

  @override
  Future<AppResult<ListingDraft>> draftFor(String? experienceId) => run(() {
    final h = host;
    if (experienceId == null) {
      return ListingDraft(
        title: '',
        summary: '',
        description: '',
        categoryId: mainCategory(h),
        cityId: h.cityId,
        inclusions: const <String>[],
        whatToBring: const <String>[],
        tags: const <String>[],
        durationMinutes: 180,
        difficulty: DifficultyLevel.easy.dbValue,
        maxGroupSize: 10,
        pricePaise: db.categories.get(mainCategory(h))?.minPricePaise ?? 50000,
        meetingPointName: '',
        cancellationHours: 24,
        beginnerFriendly: true,
        goodForSolo: true,
      );
    }
    var e = ownExperience(experienceId);
    var photos = backend.photos(e.id).map((p) => p.url).toList();
    // Carry on from the version our team asked to change. Guests see the live one.
    final asked = db.listingReviews.firstWhere((r) => r.experienceId == e.id && r.status == ListingReviewStatus.changesRequested);
    if (asked != null && e.liveVersionId != null && asked.versionId != e.liveVersionId) {
      final snap = db.experienceVersions.require(asked.versionId).snapshot;
      e = Experience.fromJson(snap).copyWith(status: e.status, liveVersionId: e.liveVersionId);
      photos = SubmitListingFn.photosIn(snap) ?? photos;
    } else if (e.status == ExperienceStatus.inReview) {
      final pending = db.listingReviews.firstWhere((r) => r.experienceId == e.id && r.status == ListingReviewStatus.pending);
      if (pending != null) photos = SubmitListingFn.photosIn(db.experienceVersions.require(pending.versionId).snapshot) ?? photos;
    }
    final city = db.cities.require(e.cityId);
    return ListingDraft(
      experienceId: e.id,
      title: e.title,
      summary: e.summary,
      description: e.description,
      categoryId: e.categoryId,
      cityId: e.cityId,
      neighbourhoodId: e.neighbourhoodId,
      inclusions: e.inclusions,
      whatToBring: e.whatToBring,
      tags: e.tags,
      durationMinutes: e.durationMinutes,
      difficulty: e.difficulty.dbValue,
      minAge: e.minAge,
      maxGroupSize: e.maxGroupSize,
      pricePaise: e.pricePaise,
      meetingPointName: e.meetingPointName,
      meetingSpot: MeetingSpot.isSet(e.meetingLat, e.meetingLng, cityLat: city.lat, cityLng: city.lng) ? (lat: e.meetingLat, lng: e.meetingLng) : null,
      cancellationHours: e.cancellationHours,
      beginnerFriendly: e.beginnerFriendly,
      goodForSolo: e.goodForSolo,
      allowCancellation: e.allowCancellation,
      allowDateChange: e.allowDateChange,
      safetyNotes: e.safetyNotes,
      soloSafetyNotes: e.soloSafetyNotes,
      rainPlan: e.rainPlan,
      photoUrls: photos,
      draftStep: e.draftStep,
      status: e.status,
      hasLiveVersion: e.liveVersionId != null,
    );
  });

  @override
  Future<AppResult<ListingSuggestion>> writeListing(String roughNotes, {String? categoryId}) => run(() async {
    if (roughNotes.trim().length < 20) throw const AppFailure.validation('Write a few sentences about your experience first.');
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    return ai.writeListing(roughNotes, categoryId: categoryId);
  });

  void _validateDraft(ListingDraft d, {bool forSubmit = false}) {
    if (d.title.trim().length < 5) throw const AppFailure.validation('Give your experience a title (at least 5 characters).');
    if (forSubmit) {
      if (d.summary.trim().isEmpty) throw const AppFailure.validation('Add a one-line summary.');
      if (d.description.trim().length < 60) throw const AppFailure.validation('Describe the experience in a few sentences.');
      if (d.meetingPointName.trim().isEmpty) throw const AppFailure.validation('Add a meeting point.');
      // Listings from before this was asked can still be edited.
      if (!d.hasLiveVersion && d.meetingSpot == null) throw const AppFailure.validation('Set the exact meeting spot in “The basics”.');
      if (!d.hasLiveVersion && d.photoUrls.length < ListingDraft.minPhotos) {
        throw const AppFailure.validation('Add at least ${ListingDraft.minPhotos} photos.');
      }
    }
    if (d.meetingSpot case final spot?) {
      final city = db.cities.require(d.cityId);
      final problem = MeetingSpot.check(spot, cityLat: city.lat, cityLng: city.lng, cityName: city.name);
      if (problem != null) throw AppFailure.validation(problem);
    }
    final min = db.categories.get(d.categoryId)?.minPricePaise ?? 0;
    if (d.pricePaise < min) throw AppFailure.validation('The minimum price for this category is ₹${min ~/ 100}.');
    if (d.pricePaise % 100 != 0) throw const AppFailure.validation('Prices are in whole rupees.');
    if (d.maxGroupSize < 1 || d.maxGroupSize > 50) throw const AppFailure.validation('Group size must be between 1 and 50.');
    if (d.durationMinutes < 30) throw const AppFailure.validation('Experiences last at least 30 minutes.');
  }

  @override
  Future<AppResult<Experience>> saveDraft(ListingDraft draft) => tx(() {
    _validateDraft(draft);
    final base = draft.experienceId == null ? null : ownExperience(draft.experienceId!);
    if (base != null && (base.status == ExperienceStatus.live || base.status == ExperienceStatus.inReview || base.status == ExperienceStatus.paused)) {
      throw const AppFailure.validation('Changes to a live listing go through “Submit for review”.');
    }
    final e = fns.submitListing.applyDraft(base, draft, host);
    db.experiences.put(e);
    fns.submitListing.putPhotos(e, draft.photoUrls);
    return e;
  });

  @override
  Future<AppResult<SubmitResult>> submit(ListingDraft draft) => run(() {
    _validateDraft(draft, forSubmit: true);
    if (draft.experienceId != null) ownExperience(draft.experienceId!);
    return fns.submitListing(draft);
  });

  @override
  Future<AppResult<void>> deleteDraft(String experienceId) => tx(() {
    final e = ownExperience(experienceId);
    if (e.status != ExperienceStatus.draft) throw const AppFailure.conflict('Only drafts can be deleted.');
    fns.submitListing.putPhotos(e, const <String>[]);
    for (final v in db.experienceVersions.where((v) => v.experienceId == e.id)) {
      db.experienceVersions.remove(v.id);
    }
    db.experiences.remove(e.id);
  });

  @override
  Future<AppResult<void>> setPaused(String experienceId, {required bool paused}) => tx(() {
    final e = ownExperience(experienceId);
    if (e.status != (paused ? ExperienceStatus.live : ExperienceStatus.paused)) {
      throw AppFailure.conflict(paused ? 'Only live listings can be paused.' : 'This listing isn’t paused.');
    }
    db.experiences.put(e.copyWith(status: paused ? ExperienceStatus.paused : ExperienceStatus.live, updatedAt: now));
  });

  @override
  Future<AppResult<int>> commissionRateFor(String categoryId) => run(() => resolveFor(host, categoryId: categoryId).rateBps, latency: false);

  @override
  Stream<List<SlotVm>> watchCalendar(String experienceId) => watch(<String>{Tables.slots, Tables.slotDiscounts}, () {
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    return (db.slots.where((s) => s.experienceId == experienceId && !s.startsAt.isBefore(today)).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
        .map(backend.slotVm)
        .toList();
  });

  @override
  Future<AppResult<int>> addSlots({
    required String experienceId,
    required DateTime startsAt,
    required int capacity,
    bool repeatWeekly = false,
    int weeks = 1,
  }) => tx(() {
    final e = ownExperience(experienceId);
    if (!startsAt.isAfter(now)) throw const AppFailure.validation('Pick a time in the future.');
    if (capacity < 1 || capacity > e.maxGroupSize) throw AppFailure.validation('Capacity must be between 1 and ${e.maxGroupSize}.');
    final count = repeatWeekly ? weeks.clamp(1, 12) : 1;
    var added = 0;
    for (int i = 0; i < count; i++) {
      final start = startsAt.add(Duration(days: 7 * i));
      final end = start.add(Duration(minutes: e.durationMinutes));
      final clash = db.slots.where((s) => s.experienceId == e.id && s.status != SlotStatus.cancelled && s.startsAt.isBefore(end) && start.isBefore(s.endsAt));
      if (clash.isNotEmpty) continue;
      db.slots.put(
        Slot(id: Ids.uuid(), experienceId: e.id, startsAt: start, endsAt: end, capacity: capacity, repeatRule: repeatWeekly ? 'weekly' : null, createdAt: now),
      );
      added++;
    }
    if (added == 0) throw const AppFailure.conflict('You already have a session at that time.');
    return added;
  });

  @override
  Future<AppResult<int>> blockDay(String experienceId, DateTime day) => tx(() {
    ownExperience(experienceId);
    final d = day.ist;
    final from = fromIst(d.year, d.month, d.day);
    final to = from.add(const Duration(days: 1));
    final slots = db.slots.where(
      (s) => s.experienceId == experienceId && !s.startsAt.isBefore(from) && s.startsAt.isBefore(to) && s.status != SlotStatus.cancelled,
    );
    final withGuests = slots.where((s) => s.seatsBooked + s.seatsHeld > 0).length;
    if (slots.isNotEmpty && withGuests == slots.length) {
      throw const AppFailure.conflict('Every session that day has guests. Cancel them one by one so guests get refunds.');
    }
    var n = 0;
    for (final s in slots.where((s) => s.seatsBooked + s.seatsHeld == 0)) {
      db.slots.put(s.copyWith(status: SlotStatus.cancelled));
      n++;
    }
    return n;
  });

  Slot _cancellable(String slotId) {
    final s = db.slots.get(slotId);
    if (s == null) throw const AppFailure.notFound('We can’t find this session.');
    ownExperience(s.experienceId);
    if (s.status == SlotStatus.cancelled) throw const AppFailure.conflict('This session is already cancelled.');
    if (!s.startsAt.isAfter(now)) throw const AppFailure.conflict('This session has already started.');
    return s;
  }

  @override
  Future<AppResult<CancelSessionVm>> cancelPreview(String slotId) => run(() {
    final s = _cancellable(slotId);
    final bookings = fns.hostCancelSession.bookingsOn(slotId);
    var refund = 0;
    for (final b in bookings) {
      refund += RefundCalculator.full(
        payers: RefundWriter(fns.hostCancelSession).payersOf(b),
        now: now,
        startsAt: s.startsAt,
        cancellationHours: b.cancellationHours,
        byHost: true,
      ).totalPaise;
    }
    return CancelSessionVm(
      slot: s,
      experience: db.experiences.require(s.experienceId),
      guests: bookings.fold<int>(0, (a, b) => a + b.guests),
      bookings: bookings.length,
      refundPaise: refund,
      hostSharePaise: bookings.where((b) => b.status == BookingStatus.confirmed).fold<int>(0, (a, b) => a + b.hostSharePaise),
      movingGuests: fns.hostCancelSession.seatsToMove(slotId),
      otherDates: fns.hostCancelSession.otherDates(slotId),
      rateBps: host.cancellationRateBps,
      rateAfterBps: fns.hostCancelSession.cancellationRateBps(host.id, andSlotId: slotId),
    );
  });

  @override
  Future<AppResult<int>> cancelSession(String slotId, String reason, {String? offerSlotId}) => run(() {
    _cancellable(slotId);
    if (reason.trim().isEmpty) throw const AppFailure.validation('Tell guests why you’re cancelling.');
    return fns.hostCancelSession(slotId, reason.trim(), offerSlotId: offerSlotId);
  });

  @override
  Future<AppResult<List<DealPreview>>> previewDeals(List<String> slotIds, int percentOff) => run(() {
    final h = host;
    return <DealPreview>[
      for (final id in slotIds)
        if (db.slots.get(id) case final s?)
          () {
            final e = ownExperience(s.experienceId);
            final check = fns.createDeal.check(id, percentOff);
            final rate = resolveFor(h, categoryId: e.categoryId, isDeal: true).rateBps;
            return DealPreview(
              slot: backend.slotVm(s),
              check: check,
              earningPerSeatPaise: check.isOk ? DealRules.hostEarningPerSeat(check.dealPricePaise, rate) : 0,
              rateBps: rate,
            );
          }(),
    ];
  }, latency: false);

  @override
  Future<AppResult<int>> createDeals(List<String> slotIds, int percentOff) => run(() {
    if (slotIds.isEmpty) throw const AppFailure.validation('Pick at least one session.');
    for (final id in slotIds) {
      ownExperience(db.slots.require(id).experienceId);
    }
    return fns.createDeal(slotIds, percentOff);
  });

  @override
  Future<AppResult<List<SlotVm>>> emptySeatSlots() => run(() => _emptySeatSlots(host));

  SessionVm _session(Slot s) {
    final bookings = db.bookings.where((b) => b.slotId == s.id && _activeBooking(b));
    final awarded = db.greatGuestAwards.all.map((a) => a.bookingGuestId).toSet();
    final guests =
        <SessionGuestVm>[
          for (final b in bookings)
            for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.status != GuestStatus.cancelled))
              SessionGuestVm(guest: g, booking: b, greatGuest: awarded.contains(g.id)),
        ]..sort((a, b) {
          if (a.booking.id != b.booking.id) return a.booking.createdAt.compareTo(b.booking.createdAt);
          return (b.guest.isOrganiser ? 1 : 0).compareTo(a.guest.isOrganiser ? 1 : 0);
        });
    return SessionVm(slot: s, experience: db.experiences.require(s.experienceId), guests: guests, deal: backend.activeDeal(s.id));
  }

  @override
  Stream<List<SessionVm>> watchSessions({DateTime? day}) => watch(_bookingTables, () {
    final h = backend.myHost;
    if (h == null) return const <SessionVm>[];
    final d = (day ?? now).ist;
    final from = fromIst(d.year, d.month, d.day);
    final to = from.add(const Duration(days: 1));
    final mine = db.experiences.where((e) => e.hostId == h.id).map((e) => e.id).toSet();
    return (db.slots
            .where((s) => mine.contains(s.experienceId) && !s.startsAt.isBefore(from) && s.startsAt.isBefore(to) && s.status != SlotStatus.cancelled)
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
        .map(_session)
        .toList();
  });

  @override
  Stream<SessionVm?> watchSession(String slotId) => watch(_bookingTables, () {
    final s = db.slots.get(slotId);
    return s == null ? null : _session(s);
  });

  @override
  Future<AppResult<CheckInResult>> checkIn({String? qrToken, String? guestId}) => run(() => fns.checkInGuest(qrToken: qrToken, guestId: guestId));

  @override
  Future<AppResult<void>> setLiveStatus(String slotId, HostLiveStatus status) => tx(() {
    final s = db.slots.require(slotId);
    final e = db.experiences.require(s.experienceId);
    if (e.hostId != host.id) throw const AppFailure.unauthorized();
    if (s.status == SlotStatus.cancelled || !TripReminder.hostCanUpdate(startsAt: s.startsAt, endsAt: s.endsAt, now: now)) {
      throw const AppFailure.validation('You can update guests from 3 hours before the start.');
    }
    db.slots.put(s.copyWith(hostStatus: status, hostStatusAt: now));
    // The others are on the guest's card. Being late is worth a buzz.
    if (status == HostLiveStatus.runningLate && s.hostStatus != status) fns.tripReminders.hostLate(s);
  });

  @override
  Future<AppResult<void>> markNoShow(String guestId) => tx(() {
    final g = db.bookingGuests.require(guestId);
    final b = db.bookings.require(g.bookingId);
    if (b.hostId != host.id) throw const AppFailure.unauthorized();
    final s = db.slots.require(b.slotId);
    if (now.isBefore(s.startsAt.add(const Duration(minutes: 30)))) {
      throw const AppFailure.validation('You can mark a no-show 30 minutes after the start.');
    }
    if (g.status != GuestStatus.booked) throw const AppFailure.conflict('This guest is already checked in or cancelled.');
    db.bookingGuests.put(g.copyWith(status: GuestStatus.noShow));
    final rest = db.bookingGuests.where((x) => x.bookingId == b.id && x.status == GuestStatus.booked);
    if (rest.isEmpty) db.bookings.put(b.copyWith(status: BookingStatus.completed, updatedAt: now));
  });

  @override
  Future<AppResult<void>> giveGreatGuest(String guestId) => tx(() {
    final g = db.bookingGuests.require(guestId);
    final b = db.bookings.require(g.bookingId);
    final h = host;
    if (b.hostId != h.id) throw const AppFailure.unauthorized();
    if (g.status != GuestStatus.checkedIn) throw const AppFailure.validation('Check the guest in first.');
    if (db.greatGuestAwards.firstWhere((a) => a.bookingGuestId == g.id) != null) throw const AppFailure.conflict('Already given.');
    db.greatGuestAwards.put(GreatGuestAward(id: Ids.uuid(), bookingGuestId: g.id, hostId: h.id, createdAt: now));
    if (g.userId != null) {
      fns.awardXp(g.userId!, XpSource.greatGuest, XpRules.greatGuest, refId: g.id);
      fns.awardXp.notify(
        g.userId!,
        NotificationType.trip,
        'You’re a Great Guest!',
        '${h.displayName} gave you a Great Guest award. +${XpRules.greatGuest} XP.',
        '/passport/levels',
      );
    }
  });

  static DateTime _payoutDay(Payout p) => (p.paidAt ?? p.releaseAt).ist;

  @override
  Stream<EarningsVm> watchEarnings() => watch(<String>{Tables.payouts, Tables.bookings, Tables.refunds, Tables.hosts, Tables.commissionRules}, () {
    final h = backend.myHost;
    if (h == null) return const EarningsVm(nextPayoutPaise: 0, onHoldPaise: 0);
    final payouts = db.payouts.where((p) => p.hostId == h.id);
    final scheduled = payouts.where((p) => p.status == PayoutStatus.scheduled).toList()..sort((a, b) => a.releaseAt.compareTo(b.releaseAt));
    final star = db.commissionRules.where((r) => r.scope == CommissionScope.starHost && CommissionResolver.isEffective(r, now));
    final nextAt = scheduled.firstOrNull?.releaseAt;

    // Months are numbered from year 0, so gaps are easy to fill.
    int index(DateTime ist) => ist.year * 12 + ist.month - 1;
    final thisMonth = index(now.ist);
    final booked = <int, List<Booking>>{};
    for (final b in db.bookings.where((b) => b.hostId == h.id && _activeBooking(b))) {
      final m = index(db.slots.require(b.slotId).startsAt.ist);
      // Later months show up once they begin.
      if (m <= thisMonth) (booked[m] ??= <Booking>[]).add(b);
    }
    final paid = <int, int>{};
    for (final p in payouts.where((p) => p.status == PayoutStatus.paid && p.paidAt != null)) {
      paid.update(index(p.paidAt!.ist), (v) => v + p.amountPaise, ifAbsent: () => p.amountPaise);
    }
    final first = <int>[...booked.keys, ...paid.keys, thisMonth].reduce((a, b) => a < b ? a : b);
    int sum(List<Booking> l, int Function(Booking b) f) => l.fold<int>(0, (a, b) => a + f(b));
    return EarningsVm(
      payoutStatus: h.payoutStatus,
      rateBps: resolveFor(h).rateBps,
      starRateBps: star.isEmpty ? 1500 : star.first.rateBps,
      nextPayoutPaise: scheduled.where((p) => p.releaseAt == nextAt).fold<int>(0, (a, p) => a + p.amountPaise),
      nextPayoutAt: nextAt,
      onHoldPaise: payouts.where((p) => p.status == PayoutStatus.onHold).fold<int>(0, (a, p) => a + p.amountPaise),
      months: <MonthEarningsVm>[
        for (var m = first; m <= thisMonth; m++)
          if (booked[m] ?? const <Booking>[] case final list)
            MonthEarningsVm(
              month: DateTime.utc(m ~/ 12, m % 12 + 1),
              grossPaise: sum(list, (b) => b.commissionBasePaise),
              commissionPaise: sum(list, (b) => b.earnedCommissionPaise),
              feeGstPaise: sum(list, (b) => b.viaHostLink ? 0 : b.commissionBasePaise - b.commissionPaise - b.hostSharePaise),
              linkFeePaise: sum(list, (b) => b.linkFeePaise),
              paidPaise: paid[m] ?? 0,
              sessions: list.map((b) => b.slotId).toSet().length,
              guests: sum(list, (b) => b.guests),
            ),
      ],
    );
  });

  @override
  Stream<Paged<PayoutVm>> watchPayouts(HostPayoutQuery query) => watch(<String>{Tables.payouts, Tables.bookings, Tables.hosts}, () {
    final h = backend.myHost;
    if (h == null) return const Paged<PayoutVm>(items: <PayoutVm>[], total: 0);
    final q = query.text.trim().toLowerCase();
    final rows = <PayoutVm>[];
    for (final p in db.payouts.where((p) => p.hostId == h.id)) {
      if (query.status != null && p.status != query.status) continue;
      if (query.month case final m?) {
        final d = _payoutDay(p);
        if (d.year != m.year || d.month != m.month) continue;
      }
      final b = db.bookings.require(p.bookingId);
      final title = db.experiences.require(b.experienceId).title;
      if (q.isNotEmpty && !b.code.toLowerCase().contains(q) && !title.toLowerCase().contains(q)) continue;
      rows.add(PayoutVm(payout: p, booking: b, experienceTitle: title));
    }
    rows.sort((a, b) => _payoutDay(b.payout).compareTo(_payoutDay(a.payout)));
    return Paged<PayoutVm>.of(rows, page: query.page, pageSize: query.pageSize);
  });

  @override
  Future<AppResult<StarHostVm>> starHost() => run(() {
    final h = host;
    final criteria = StarHostRules.criteria(
      ratingAvg: h.ratingAvg,
      cancellationRateBps: h.cancellationRateBps,
      replyMinutesAvg: h.responseMinutesAvg ?? 60,
      guestsHosted: h.guestsHosted,
    );
    final star = db.commissionRules.where((r) => r.scope == CommissionScope.starHost && CommissionResolver.isEffective(r, now));
    return StarHostVm(
      host: h,
      criteria: criteria,
      overall: StarHostRules.overall(criteria),
      currentRateBps: resolveFor(h).rateBps,
      starRateBps: star.isEmpty ? 1500 : star.first.rateBps,
    );
  });

  @override
  Future<AppResult<HostApplication>> apply({
    required String businessName,
    required String cityId,
    required List<String> categories,
    required int yearsRunning,
    String? instagramUrl,
    String? websiteUrl,
    required String about,
  }) => run(() {
    if (businessName.trim().length < 2) throw const AppFailure.validation('Add your name or business name.');
    if (categories.isEmpty) throw const AppFailure.validation('Pick at least one category.');
    if (about.trim().length < 40) throw const AppFailure.validation('Tell us a bit more (at least 40 characters).');
    final existing = db.hostApplications.firstWhere(
      (a) => a.userId == me && (a.status == HostApplicationStatus.submitted || a.status == HostApplicationStatus.trialScheduled),
    );
    if (existing != null) throw const AppFailure.conflict('Your application is already being reviewed.');
    final a = HostApplication(
      id: Ids.uuid(),
      userId: me,
      businessName: businessName.trim(),
      cityId: cityId,
      categories: categories,
      yearsRunning: yearsRunning,
      instagramUrl: instagramUrl,
      websiteUrl: websiteUrl,
      about: about.trim(),
      createdAt: now,
    );
    db.hostApplications.put(a);
    return a;
  });

  @override
  Stream<HostApplication?> watchMyApplication() => watch(<String>{Tables.hostApplications}, () {
    final id = backend.meIdOrNull;
    final apps = db.hostApplications.where((a) => a.userId == id)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return apps.isEmpty ? null : apps.first;
  });

  @override
  Future<AppResult<void>> bookTrialVisit(DateTime at) => tx(() {
    final app = (db.hostApplications.where((a) => a.userId == me).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).firstOrNull;
    if (app == null) throw const AppFailure.notFound('We can’t find your application.');
    if (!at.isAfter(now)) throw const AppFailure.validation('Pick a date in the future.');
    db.hostApplications.put(app.copyWith(trialVisitAt: at));
  });

  @override
  Future<AppResult<void>> payoutSetupReturned(VendorType kind, HostPayoutStatus status) => tx(() {
    final h = host;
    final active = status == HostPayoutStatus.active;
    db.hosts.put(
      h.copyWith(
        vendorType: kind,
        payoutStatus: status,
        payoutAccountRef: active ? h.payoutAccountRef ?? 'acc_mock_${h.id.substring(0, 8)}' : h.payoutAccountRef,
        onboardingSteps: <String, bool>{...h.onboardingSteps, OnboardingSteps.payout: active},
      ),
    );
  });

  @override
  Stream<HostReviewsVm> watchReviews() => watch(<String>{Tables.reviews, Tables.hosts, Tables.reports}, () {
    final h = backend.myHost;
    if (h == null) return const HostReviewsVm(average: 0, count: 0, distribution: <int, int>{}, reviews: <HostReviewVm>[]);
    final mine = <String, Experience>{for (final e in db.experiences.where((e) => e.hostId == h.id)) e.id: e};
    final rows = db.reviews.where((r) => mine.containsKey(r.experienceId)).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return HostReviewsVm(
      average: h.ratingAvg,
      count: h.ratingCount,
      distribution: <int, int>{for (var i = 5; i >= 1; i--) i: rows.where((r) => r.rating == i).length},
      reviews: <HostReviewVm>[
        for (final r in rows)
          HostReviewVm(
            vm: backend.reviewVm(r),
            experienceTitle: mine[r.experienceId]!.title,
            canEditReply: r.hostRepliedAt == null || r.hostRepliedAt!.add(HostReviewsVm.replyEditFor).isAfter(now),
          ),
      ],
    );
  });
}

// ----------------------------------------------------------- listing reviews

class MockListingReviewRepository extends MockRepo implements ListingReviewRepository {
  MockListingReviewRepository(super.backend, super.fns);

  void _requireAdmin() {
    if (!(backend.session?.isAdmin ?? false)) throw const AppFailure.unauthorized('Admins only.');
  }

  ListingReviewVm _vm(ListingReview r) {
    final e = db.experiences.require(r.experienceId);
    final v = db.experienceVersions.require(r.versionId);
    final live = e.liveVersionId == null || e.liveVersionId == r.versionId ? null : db.experienceVersions.get(e.liveVersionId!);
    return ListingReviewVm(
      review: r,
      experience: e,
      hostName: db.hosts.get(e.hostId)?.displayName ?? '',
      version: v,
      liveVersion: live,
      changeKind: v.changeKind,
      waiting: (r.decidedAt ?? now).difference(r.submittedAt),
    );
  }

  static const Set<String> _reviewTables = <String>{Tables.listingReviews, Tables.experiences};

  static int _oldestFirst(ListingReview a, ListingReview b) {
    final c = a.submittedAt.compareTo(b.submittedAt);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  @override
  Stream<Paged<ListingReviewVm>> watchReviews(ListingReviewQuery query) => watch(_reviewTables, () {
    final q = query.text.trim().toLowerCase();
    final rows = db.listingReviews.where((r) {
      if ((r.status != ListingReviewStatus.pending) != query.decided) return false;
      if (query.decided && r.decidedAt == null) return false;
      final day = (query.decided ? r.decidedAt! : r.submittedAt).istDate;
      if ((query.from != null && day.isBefore(query.from!)) || (query.to != null && day.isAfter(query.to!))) return false;
      final e = db.experiences.require(r.experienceId);
      final edit = e.liveVersionId != null && e.liveVersionId != r.versionId;
      final kind = switch (query.filter) {
        ListingQueueFilter.all => true,
        ListingQueueFilter.newListing => !edit && r.level != ReviewLevel.spotCheck,
        ListingQueueFilter.bigEdit => edit && r.level == ReviewLevel.quick,
        ListingQueueFilter.spotCheck => r.level == ReviewLevel.spotCheck,
      };
      if (!kind) return false;
      return q.isEmpty || e.title.toLowerCase().contains(q) || (db.hosts.get(e.hostId)?.displayName ?? '').toLowerCase().contains(q);
    }).toList()..sort(query.decided ? (a, b) => b.decidedAt!.compareTo(a.decidedAt!) : _oldestFirst);
    return Paged<ListingReview>.of(rows, page: query.page).map(_vm);
  });

  @override
  Stream<ListingReviewVm?> watchReview(String reviewId) => watch(_reviewTables, () {
    final r = db.listingReviews.get(reviewId);
    return r == null ? null : _vm(r);
  });

  @override
  Stream<String?> watchNextWaiting(String reviewId) => watch(_reviewTables, () {
    final here = db.listingReviews.get(reviewId);
    final waiting = db.listingReviews.where((r) => r.status == ListingReviewStatus.pending && r.id != reviewId).toList()..sort(_oldestFirst);
    return (waiting.where((r) => here != null && _oldestFirst(r, here) > 0).firstOrNull ?? waiting.firstOrNull)?.id;
  });

  @override
  Future<AppResult<void>> approve(String reviewId) => run(() {
    _requireAdmin();
    return fns.adminReviewListing(reviewId, ListingReviewStatus.approved);
  });

  @override
  Future<AppResult<void>> requestChanges(String reviewId, List<Map<String, dynamic>> changes) => run(() {
    _requireAdmin();
    if (changes.isEmpty) throw const AppFailure.validation('Add at least one change for the host.');
    return fns.adminReviewListing(reviewId, ListingReviewStatus.changesRequested, changes: changes);
  });

  @override
  Future<AppResult<void>> reject(String reviewId, String reason) => run(() {
    _requireAdmin();
    if (reason.trim().isEmpty) throw const AppFailure.validation('Give the host a reason.');
    return fns.adminReviewListing(reviewId, ListingReviewStatus.rejected, reason: reason.trim());
  });
}

// --------------------------------------------------------------- commission

class MockCommissionRepository extends MockRepo with _HostHelpers implements CommissionRepository {
  MockCommissionRepository(super.backend, super.fns);

  @override
  Stream<List<CommissionRule>> watchRules() => watch(<String>{Tables.commissionRules}, () {
    return db.commissionRules.all..sort((a, b) {
      final s = a.scope.index.compareTo(b.scope.index);
      if (s != 0) return s;
      final t = '${a.categoryId ?? ''}${a.hostId ?? ''}'.compareTo('${b.categoryId ?? ''}${b.hostId ?? ''}');
      return t != 0 ? t : b.version.compareTo(a.version);
    });
  });

  @override
  Future<AppResult<HostCommissionVm>> forMyHost() => run(() {
    final h = host;
    final cat = mainCategory(h);
    final current = resolveFor(h, categoryId: cat);
    final future = db.commissionRules.where((r) => r.effectiveFrom.isAfter(now)).map((r) => r.effectiveFrom).toList()..sort();
    ResolvedCommission? scheduled;
    for (final at in future) {
      final r = resolveFor(h, categoryId: cat, at: at);
      if (r.rateBps != current.rateBps || r.ruleId != current.ruleId) {
        scheduled = r;
        break;
      }
    }
    final cats = db.experiences.where((e) => e.hostId == h.id).map((e) => e.categoryId).toSet();
    final history = db.commissionRules.where(
      (r) => switch (r.scope) {
        CommissionScope.standard => true,
        CommissionScope.starHost => true,
        CommissionScope.deal => true,
        CommissionScope.category => cats.contains(r.categoryId),
        CommissionScope.host => r.hostId == h.id,
      },
    )..sort((a, b) => b.effectiveFrom.compareTo(a.effectiveFrom));
    final notices = db.commissionNotices.where((n) => n.hostId == h.id && n.cancelledAt == null && n.effectiveFrom.isAfter(now)).toList()
      ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    final star = db.commissionRules.where((r) => r.scope == CommissionScope.starHost && CommissionResolver.isEffective(r, now));
    return HostCommissionVm(
      current: current,
      scheduled: scheduled,
      gatewayFeesPaidBy: backend.configString('gateway_fee_payer', 'platform') == 'host' ? 'You' : 'Elsewhrr',
      history: history,
      exampleBasePaise: 100000,
      exampleCommissionPaise: PricingEngine.commission(100000, current.rateBps),
      exampleScheduledCommissionPaise: scheduled == null ? null : PricingEngine.commission(100000, scheduled.rateBps),
      isStarHost: h.isStarHost,
      starRateBps: star.isEmpty ? 1500 : star.first.rateBps,
      notice: notices.isEmpty ? null : notices.first,
    );
  });

  @override
  Future<AppResult<CommissionRule>> scheduleChange({
    required CommissionScope scope,
    String? categoryId,
    String? hostId,
    required int rateBps,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    required String reason,
  }) => run(() {
    if (rateBps < 0 || rateBps > 5000) throw const AppFailure.validation('Rates must be between 0% and 50%.');
    if (reason.trim().isEmpty) throw const AppFailure.validation('Add a reason hosts will see.');
    if (scope == CommissionScope.category && categoryId == null) throw const AppFailure.validation('Pick a category.');
    if (scope == CommissionScope.host && hostId == null) throw const AppFailure.validation('Pick a host.');
    if (effectiveTo != null && !effectiveTo.isAfter(effectiveFrom)) throw const AppFailure.validation('The end date must be after the start.');
    return fns.updateCommissionRule(
      scope: scope,
      categoryId: categoryId,
      hostId: hostId,
      rateBps: rateBps,
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveTo,
      reason: reason.trim(),
    );
  });

  @override
  Future<AppResult<void>> cancelScheduled(String ruleId) => run(() => fns.updateCommissionRule.cancel(ruleId));

  @override
  Future<AppResult<BookingCommissionCheck>> checkBooking(String code) => run(() {
    final b = backend.bookingByIdOrCode(code.trim().toUpperCase());
    if (b == null) throw const AppFailure.notFound('No booking with that code.');
    final rule = db.commissionRules.get(b.commissionVersionId);
    if (rule == null) throw const AppFailure.notFound('The rule for this booking was removed.');
    return BookingCommissionCheck(
      booking: b,
      rule: rule,
      experienceTitle: db.experiences.require(b.experienceId).title,
      hostName: db.hosts.require(b.hostId).displayName,
    );
  });

  @override
  Stream<List<CommissionNotice>> watchNotices() => watch(<String>{Tables.commissionNotices}, () {
    final h = backend.myHost;
    if (h == null) return const <CommissionNotice>[];
    return db.commissionNotices.where((n) => n.hostId == h.id)..sort((a, b) => b.effectiveFrom.compareTo(a.effectiveFrom));
  });
}
