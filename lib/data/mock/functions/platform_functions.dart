import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../domain/commission/commission_resolver.dart';
import '../../../domain/deals/deal_rules.dart';
import '../../../domain/hosts/onboarding_steps.dart';
import '../../../domain/refunds/cancellation_policy.dart';
import '../../../domain/reviews/review_level_decider.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/host_repository.dart';
import '../mock_ai.dart';
import '../mock_database.dart';
import 'booking_functions.dart';
import 'function_base.dart';

/// `submit-listing`: decides the review level and runs the AI pre-check.
class SubmitListingFn extends MockFunction {
  SubmitListingFn(super.backend);

  @override
  String get name => 'submit-listing';

  static String? _text(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  /// Photos travel in the version snapshot, so guests only see approved ones.
  static List<String>? photosIn(Map<String, dynamic> snapshot) => (snapshot['photos'] as List<dynamic>?)?.cast<String>();

  void putPhotos(Experience e, List<String> urls) {
    final old = <String, ExperiencePhoto>{for (final p in db.experiencePhotos.where((p) => p.experienceId == e.id)) p.url: p};
    for (final p in old.values) {
      db.experiencePhotos.remove(p.id);
    }
    for (final (i, url) in urls.indexed) {
      db.experiencePhotos.put(
        old[url]?.copyWith(sortOrder: i) ??
            ExperiencePhoto(id: Ids.uuid(), experienceId: e.id, url: url, sortOrder: i, alt: i == 0 ? e.title : '${e.title}, photo ${i + 1}'),
      );
    }
  }

  Experience applyDraft(Experience? base, ListingDraft d, Host host) {
    final slugBase = d.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    var slug = base?.slug ?? slugBase;
    if (base == null) {
      var i = 2;
      while (db.experiences.firstWhere((e) => e.slug == slug) != null) {
        slug = '$slugBase-${i++}';
      }
    }
    final city = db.cities.require(d.cityId);
    return Experience(
      id: base?.id ?? Ids.uuid(),
      hostId: host.id,
      cityId: d.cityId,
      neighbourhoodId: d.neighbourhoodId,
      categoryId: d.categoryId,
      title: d.title.trim(),
      slug: slug,
      summary: d.summary.trim(),
      description: d.description.trim(),
      inclusions: d.inclusions,
      whatToBring: d.whatToBring,
      tags: d.tags,
      durationMinutes: d.durationMinutes,
      difficulty: DifficultyLevel.values.firstWhere((x) => x.dbValue == d.difficulty, orElse: () => DifficultyLevel.easy),
      minAge: d.minAge,
      maxGroupSize: d.maxGroupSize,
      pricePaise: d.pricePaise,
      meetingPointName: d.meetingPointName.trim(),
      meetingLat: d.meetingSpot?.lat ?? base?.meetingLat ?? city.lat,
      meetingLng: d.meetingSpot?.lng ?? base?.meetingLng ?? city.lng,
      cancellationHours: d.cancellationHours,
      beginnerFriendly: d.beginnerFriendly,
      goodForSolo: d.goodForSolo,
      allowCancellation: d.allowCancellation,
      allowDateChange: d.allowDateChange,
      safetyNotes: _text(d.safetyNotes),
      soloSafetyNotes: _text(d.soloSafetyNotes),
      rainPlan: _text(d.rainPlan),
      draftStep: d.draftStep,
      isMystery: base?.isMystery ?? false,
      status: base?.status ?? ExperienceStatus.draft,
      liveVersionId: base?.liveVersionId,
      ratingAvg: base?.ratingAvg ?? 0,
      ratingCount: base?.ratingCount ?? 0,
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<SubmitResult> call(ListingDraft draft) async {
    final host = backend.myHost;
    if (host == null) throw const AppFailure.unauthorized('Only hosts can submit listings.');
    final base = draft.experienceId == null ? null : db.experiences.get(draft.experienceId!);
    final next = applyDraft(base, draft, host);
    final liveSnapshot = base?.liveVersionId == null ? null : db.experienceVersions.get(base!.liveVersionId!)?.snapshot;
    Map<String, dynamic> snapshot(Experience e) => <String, dynamic>{...e.toJson(), 'photos': draft.photoUrls};
    final kind = ReviewLevelDecider.classify(liveSnapshot, next.toJson());
    final approved = db.experiences.where((e) => e.hostId == host.id && e.liveVersionId != null).isNotEmpty;
    final autoCount = db.listingReviews
        .where((r) => (r.level == ReviewLevel.auto || r.level == ReviewLevel.spotCheck) && db.experiences.get(r.experienceId)?.hostId == host.id)
        .length;
    final decision = ReviewLevelDecider.decide(kind: kind, hostHasApprovedListing: approved, isStarHost: host.isStarHost, sampleCounter: autoCount);
    final peers =
        db.experiences
            .where((e) => e.cityId == next.cityId && e.categoryId == next.categoryId && e.id != next.id && e.status == ExperienceStatus.live)
            .map((e) => e.pricePaise)
            .toList()
          ..sort();
    final flags = ReviewLevelDecider.preCheck(
      whatToBring: next.whatToBring,
      cancellationHours: next.cancellationHours,
      meetingPointName: next.meetingPointName,
      pricePaise: next.pricePaise,
      medianPricePaise: peers.isEmpty ? null : peers[peers.length ~/ 2],
      text: '${next.title} ${next.summary} ${next.description} ${next.tags.join(' ')}',
    ).map((f) => f.toJson()).toList();

    return db.transaction(() async {
      final versionNo = db.experienceVersions.where((v) => v.experienceId == next.id).fold<int>(0, (a, v) => v.version > a ? v.version : a) + 1;
      final version = ExperienceVersion(
        id: Ids.uuid(),
        experienceId: next.id,
        version: versionNo,
        snapshot: snapshot(next),
        changeKind: kind.dbValue,
        createdAt: now,
      );
      var saved = next;
      if (decision.liveImmediately) {
        // New counts from going live, not from starting the draft.
        saved = next.copyWith(status: ExperienceStatus.live, liveVersionId: version.id, createdAt: next.liveVersionId == null ? now : next.createdAt);
        db.experienceVersions.put(version.copyWith(snapshot: snapshot(saved)));
        putPhotos(saved, draft.photoUrls);
      } else {
        saved = next.copyWith(status: ExperienceStatus.inReview);
        db.experienceVersions.put(version.copyWith(snapshot: snapshot(saved)));
        if (saved.liveVersionId == null) putPhotos(saved, draft.photoUrls);
      }
      db.experiences.put(saved);
      if (base == null || base.pricePaise != saved.pricePaise) {
        db.priceHistory.put(PriceHistory(id: Ids.uuid(), experienceId: saved.id, pricePaise: saved.pricePaise, effectiveFrom: now));
      }
      // Any older pending review for this listing is superseded.
      for (final r in db.listingReviews.where(
        (r) => r.experienceId == saved.id && (r.status == ListingReviewStatus.pending || r.status == ListingReviewStatus.changesRequested),
      )) {
        db.listingReviews.put(r.copyWith(status: ListingReviewStatus.rejected, rejectReason: 'Superseded by a newer version', decidedAt: now));
      }
      if (decision.level != ReviewLevel.auto) {
        db.listingReviews.put(
          ListingReview(id: Ids.uuid(), experienceId: saved.id, versionId: version.id, level: decision.level, aiFlags: flags, submittedAt: now),
        );
      } else {
        db.listingReviews.put(
          ListingReview(
            id: Ids.uuid(),
            experienceId: saved.id,
            versionId: version.id,
            level: ReviewLevel.auto,
            status: ListingReviewStatus.approved,
            aiFlags: flags,
            decidedAt: now,
            submittedAt: now,
          ),
        );
      }
      if (!(host.onboardingSteps[OnboardingSteps.firstListing] ?? false)) {
        db.hosts.put(host.copyWith(onboardingSteps: <String, bool>{...host.onboardingSteps, OnboardingSteps.firstListing: true}));
      }
      return SubmitResult(experience: saved, level: decision.level.dbValue, etaLabel: decision.etaLabel, liveNow: decision.liveImmediately, flags: flags);
    });
  }
}

/// `admin-review-listing`
class AdminReviewListingFn extends MockFunction {
  AdminReviewListingFn(super.backend);

  @override
  String get name => 'admin-review-listing';

  Future<void> call(String reviewId, ListingReviewStatus decision, {List<Map<String, dynamic>>? changes, String? reason}) async {
    final r = db.listingReviews.require(reviewId);
    if (r.status != ListingReviewStatus.pending) throw const AppFailure.conflict('This review was already decided.');
    final e = db.experiences.require(r.experienceId);
    final host = db.hosts.require(e.hostId);
    await db.transaction(() async {
      db.listingReviews.put(
        r.copyWith(status: decision, requestedChanges: changes ?? r.requestedChanges, rejectReason: reason, reviewerId: backend.meId, decidedAt: now),
      );
      switch (decision) {
        case ListingReviewStatus.approved:
          final v = db.experienceVersions.require(r.versionId);
          // New counts from going live, not from starting the draft. The version
          // keeps the date too, as it's what people see while an edit is in review.
          final since = e.liveVersionId == null ? now : e.createdAt;
          final approved = Experience.fromJson(v.snapshot).copyWith(status: ExperienceStatus.live, liveVersionId: v.id, createdAt: since, updatedAt: now);
          db.experienceVersions.put(v.copyWith(snapshot: <String, dynamic>{...v.snapshot, 'created_at': approved.toJson()['created_at']}));
          db.experiences.put(approved.copyWith(ratingAvg: e.ratingAvg, ratingCount: e.ratingCount));
          final photos = SubmitListingFn.photosIn(v.snapshot);
          if (photos != null) SubmitListingFn(backend).putPhotos(approved, photos);
          db.hosts.put(
            host.copyWith(
              onboardingSteps: <String, bool>{
                ...host.onboardingSteps,
                OnboardingSteps.goLive: true,
                // A full review includes the trial visit.
                if (r.level == ReviewLevel.full) OnboardingSteps.trialVisit: true,
              },
            ),
          );
          notify(host.userId, NotificationType.host, 'Listing approved', '${approved.title} is live. Add sessions so guests can book.', '/host/listings');
        case ListingReviewStatus.changesRequested:
          if (e.liveVersionId == null) db.experiences.put(e.copyWith(status: ExperienceStatus.changesRequested));
          if (e.liveVersionId != null) {
            final live = db.experienceVersions.require(e.liveVersionId!);
            db.experiences.put(Experience.fromJson(live.snapshot).copyWith(status: ExperienceStatus.live));
          }
          notify(host.userId, NotificationType.host, 'Changes requested', 'We need a few changes to ${e.title} before it goes live.', '/host/listings');
        case ListingReviewStatus.rejected:
          if (e.liveVersionId == null) {
            db.experiences.put(e.copyWith(status: ExperienceStatus.rejected));
          } else {
            final live = db.experienceVersions.require(e.liveVersionId!);
            db.experiences.put(Experience.fromJson(live.snapshot).copyWith(status: ExperienceStatus.live));
          }
          notify(host.userId, NotificationType.host, 'Listing not approved', reason ?? 'Your listing wasn’t approved.', '/host/listings');
        case ListingReviewStatus.pending:
          break;
      }
      audit('listing.${decision.dbValue}', 'listing_reviews', r.id, after: <String, dynamic>{'experience_id': e.id, 'reason': ?reason});
    });
  }
}

/// `create-deal`
class CreateDealFn extends MockFunction {
  CreateDealFn(super.backend);

  @override
  String get name => 'create-deal';

  DealCheck check(String slotId, int percent) {
    final slot = db.slots.require(slotId);
    final e = db.experiences.require(slot.experienceId);
    final vm = backend.slotVm(slot);
    return DealRules.validate(
      now: now,
      slotStartsAt: slot.startsAt,
      percentOff: percent,
      currentPricePaise: e.pricePaise,
      categoryMinPricePaise: db.categories.require(e.categoryId).minPricePaise,
      history: db.priceHistory.where((p) => p.experienceId == e.id),
      seatsLeft: vm.seatsLeft,
      windowHours: backend.configInt('deal_window_hours', 72),
      maxPercent: backend.configInt('deal_max_percent', 40),
      referenceDays: backend.configInt('deal_reference_days', 30),
    );
  }

  Future<int> call(List<String> slotIds, int percent) async {
    final host = backend.myHost;
    if (host == null) throw const AppFailure.unauthorized('Only hosts can create deals.');
    final checks = <String, DealCheck>{for (final id in slotIds) id: check(id, percent)};
    final bad = checks.values.where((c) => !c.isOk).toList();
    if (bad.isNotEmpty) throw AppFailure.validation(bad.first.failure!.message, code: bad.first.failure!.code);
    await db.transaction(() async {
      for (final e in checks.entries) {
        final slot = db.slots.require(e.key);
        for (final old in db.slotDiscounts.where((d) => d.slotId == slot.id && d.isActive)) {
          db.slotDiscounts.put(old.copyWith(isActive: false, endsAt: now));
        }
        db.slotDiscounts.put(
          SlotDiscount(
            id: Ids.uuid(),
            slotId: slot.id,
            percentOff: percent,
            referencePricePaise: e.value.referencePricePaise,
            dealPricePaise: e.value.dealPricePaise,
            startsAt: now,
            endsAt: slot.startsAt,
            createdBy: host.userId,
          ),
        );
        final exp = db.experiences.require(slot.experienceId);
        // Deal alerts to people who wishlisted it (max 1/day per user).
        for (final w in db.wishlists.where((w) => w.experienceId == exp.id)) {
          final today = db.notifications.where(
            (n) => n.userId == w.userId && n.type == NotificationType.deal && n.createdAt.isAfter(now.subtract(const Duration(days: 1))),
          );
          if (today.length >= backend.configInt('deal_alerts_per_day', 1)) continue;
          notify(
            w.userId,
            NotificationType.deal,
            '$percent% off ${exp.title}',
            '${slot.startsAt.dayTime} is now ${Money.format(e.value.dealPricePaise)} (was ${Money.format(e.value.referencePricePaise)}). ${backend.slotVm(slot).seatsLeft} seats left.',
            'elsewhrr://experience/${exp.slug}',
          );
        }
      }
    });
    return checks.length;
  }
}

/// `update-commission-rule`: always a new version row.
class UpdateCommissionRuleFn extends MockFunction {
  UpdateCommissionRuleFn(super.backend);

  @override
  String get name => 'update-commission-rule';

  Future<CommissionRule> call({
    required CommissionScope scope,
    String? categoryId,
    String? hostId,
    required int rateBps,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    required String reason,
  }) async {
    final me = backend.meId;
    if (!backend.rolesOf(me).contains(AppRole.adminFinance)) {
      throw const AppFailure.unauthorized('Only finance admins can change commission.');
    }
    bool sameTarget(CommissionRule r) => r.scope == scope && r.categoryId == categoryId && r.hostId == hostId;
    final family = db.commissionRules.where(sameTarget).toList()..sort((a, b) => a.version.compareTo(b.version));
    final current = family.where((r) => CommissionResolver.isEffective(r, effectiveFrom.subtract(const Duration(seconds: 1)))).toList();
    // A host's first personal rate replaces whatever they pay now.
    final host = scope == CommissionScope.host ? db.hosts.require(hostId!) : null;
    final paying = host == null || current.isNotEmpty
        ? null
        : CommissionResolver.resolve(
            rules: db.commissionRules.all,
            hostId: host.id,
            isStarHost: host.isStarHost,
            categoryId: db.experiences.firstWhere((e) => e.hostId == host.id)?.categoryId ?? '',
            isDeal: false,
            at: effectiveFrom.subtract(const Duration(seconds: 1)),
          );
    final oldRate = paying?.rateBps ?? (current.isEmpty ? (family.isEmpty ? 0 : family.last.rateBps) : current.last.rateBps);
    final err = CommissionResolver.validateChange(
      oldRateBps: oldRate,
      newRateBps: rateBps,
      effectiveFrom: effectiveFrom,
      now: now,
      noticeDays: backend.configInt('commission_notice_days', 30),
    );
    if (err != null) throw AppFailure.validation(err);
    if (family.any((r) => r.effectiveFrom.isAfter(now) && r.effectiveFrom != effectiveFrom)) {
      throw const AppFailure.conflict('There’s already a scheduled change for this rule. Cancel it first.');
    }
    return db.transaction(() async {
      // End the currently-open version at the new start (closing a period is
      // the only change made to an existing row; its rate never changes).
      for (final r in family.where((r) => r.effectiveTo == null || r.effectiveTo!.isAfter(effectiveFrom))) {
        if (!r.effectiveFrom.isBefore(effectiveFrom)) continue;
        db.commissionRules.put(r.copyWith(effectiveTo: effectiveFrom));
      }
      final rule = CommissionRule(
        id: Ids.uuid(),
        scope: scope,
        categoryId: categoryId,
        hostId: hostId,
        rateBps: rateBps,
        reason: reason,
        version: (family.isEmpty ? 0 : family.last.version) + 1,
        effectiveFrom: effectiveFrom,
        effectiveTo: effectiveTo,
        createdBy: me,
        createdAt: now,
      );
      db.commissionRules.put(rule);
      final affected = switch (scope) {
        CommissionScope.host => db.hosts.where((h) => h.id == hostId),
        CommissionScope.starHost => db.hosts.where((h) => h.isStarHost),
        _ => db.hosts.all,
      };
      for (final h in affected) {
        db.commissionNotices.put(
          CommissionNotice(
            id: Ids.uuid(),
            ruleId: rule.id,
            hostId: h.id,
            oldRateBps: oldRate,
            newRateBps: rateBps,
            effectiveFrom: effectiveFrom,
            notifiedAt: now,
          ),
        );
        notify(
          h.userId,
          NotificationType.host,
          'Commission ${rateBps > oldRate ? 'increase' : 'change'} on ${effectiveFrom.longDate}',
          '${Money.formatBps(oldRate)} → ${Money.formatBps(rateBps)}. $reason',
          '/host/commission',
        );
      }
      audit(
        'commission.schedule',
        'commission_rules',
        rule.id,
        before: <String, dynamic>{'rate_bps': oldRate},
        after: <String, dynamic>{'rate_bps': rateBps, 'effective_from': effectiveFrom.toIso8601String()},
      );
      return rule;
    });
  }

  Future<void> cancel(String ruleId) async {
    final rule = db.commissionRules.require(ruleId);
    if (!rule.effectiveFrom.isAfter(now)) throw const AppFailure.conflict('This change has already started and can’t be cancelled.');
    if (!backend.rolesOf(backend.meId).contains(AppRole.adminFinance)) {
      throw const AppFailure.unauthorized('Only finance admins can change commission.');
    }
    await db.transaction(() async {
      db.commissionRules.remove(rule.id);
      // Re-open the previous version.
      final prev = db.commissionRules
          .where((r) => r.scope == rule.scope && r.categoryId == rule.categoryId && r.hostId == rule.hostId && r.effectiveTo == rule.effectiveFrom)
          .toList();
      for (final p in prev) {
        db.commissionRules.put(p.copyWith(effectiveTo: null));
      }
      for (final n in db.commissionNotices.where((n) => n.ruleId == rule.id)) {
        db.commissionNotices.put(n.copyWith(cancelledAt: now));
        final h = db.hosts.require(n.hostId);
        notify(
          h.userId,
          NotificationType.host,
          'Commission change cancelled',
          'The change planned for ${rule.effectiveFrom.longDate} won’t happen.',
          '/host/commission',
        );
      }
      audit('commission.cancel', 'commission_rules', rule.id, before: <String, dynamic>{'rate_bps': rule.rateBps});
    });
  }
}

/// `send-friend-request`
class SendFriendRequestFn extends MockFunction {
  SendFriendRequestFn(super.backend);

  @override
  String get name => 'send-friend-request';

  Future<void> call(String toUserId) async {
    final me = backend.meId;
    if (me == toUserId) throw const AppFailure.validation('That’s you!');
    if (db.blocks.contains('$toUserId|$me') || db.blocks.contains('$me|$toUserId')) {
      throw const AppFailure.validation('You can’t add this person.');
    }
    final ids = <String>[me, toUserId]..sort();
    if (db.friendships.contains('${ids[0]}|${ids[1]}')) throw const AppFailure.conflict('You’re already friends.');
    final incoming = db.friendRequests.firstWhere((r) => r.fromUserId == toUserId && r.toUserId == me && r.status == FriendRequestStatus.pending);
    await db.transaction(() async {
      if (incoming != null) {
        db.friendRequests.put(incoming.copyWith(status: FriendRequestStatus.accepted));
        db.friendships.put(Friendship(userA: ids[0], userB: ids[1], createdAt: now));
        return;
      }
      final existing = db.friendRequests.firstWhere((r) => r.fromUserId == me && r.toUserId == toUserId);
      db.friendRequests.put(FriendRequest(id: existing?.id ?? Ids.uuid(), fromUserId: me, toUserId: toUserId, createdAt: now));
      notify(
        toUserId,
        NotificationType.friend,
        '${backend.displayName(me).split(' ').first} wants to be friends',
        '${backend.displayName(me)} sent you a friend request.',
        '/social/friends?tab=requests',
      );
    });
  }
}

/// `match-contacts`: receives SHA-256 hashes only.
class MatchContactsFn extends MockFunction {
  MatchContactsFn(super.backend, this.hasher);

  /// Same hashing the device uses (SHA-256 of E.164 phone).
  final String Function(String phoneE164) hasher;

  @override
  String get name => 'match-contacts';

  List<Profile> call(List<String> hashes) {
    final set = hashes.toSet();
    final me = backend.meIdOrNull;
    return db.profiles.where((p) => p.id != me && p.phoneE164 != null && p.findableByPhone && !p.isDeleted && set.contains(hasher(p.phoneE164!))).toList();
  }
}

/// `request-data-export`
class RequestDataExportFn extends MockFunction {
  RequestDataExportFn(super.backend);

  @override
  String get name => 'request-data-export';

  Future<DataExportRequest> call() async {
    final me = backend.meId;
    final req = DataExportRequest(id: Ids.uuid(), userId: me, createdAt: now);
    db.dataExportRequests.put(req);
    unawaited(
      Future<void>.delayed(const Duration(seconds: 2), () {
        final r = db.dataExportRequests.get(req.id);
        if (r == null) return;
        db.dataExportRequests.put(r.copyWith(status: ExportStatus.processing));
        Future<void>.delayed(const Duration(seconds: 3), () {
          final r2 = db.dataExportRequests.get(req.id);
          if (r2 == null) return;
          db.dataExportRequests.put(
            r2.copyWith(status: ExportStatus.ready, fileUrl: 'elsewhrr-export-${req.id.substring(0, 8)}.json', completedAt: backend.now),
          );
          notify(me, NotificationType.system, 'Your data is ready', 'Your Elsewhrr data export is ready to download.', '/account/privacy');
        });
      }),
    );
    return req;
  }
}

/// `request-account-deletion`: cancels upcoming bookings (refund per policy)
/// and schedules deletion in 14 days.
class RequestAccountDeletionFn extends MockFunction {
  RequestAccountDeletionFn(super.backend, this.cancelBooking);

  final CancelBookingFn cancelBooking;

  @override
  String get name => 'request-account-deletion';

  Future<DeletionRequest> call({String? reason}) async {
    final me = backend.meId;
    final upcoming = db.bookings.where(
      (b) => b.userId == me && (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends || b.status == BookingStatus.pendingPayment),
    );
    for (final b in upcoming) {
      await cancelBooking(me, b.id, reason: 'Account deletion', always: true);
    }
    final req = DeletionRequest(id: Ids.uuid(), userId: me, reason: reason, scheduledFor: now.add(const Duration(days: 14)), createdAt: now);
    db.deletionRequests.put(req);
    return req;
  }
}

/// `support-assistant-reply`: answers from FAQs + the user's bookings.
class SupportAssistantReplyFn extends MockFunction {
  SupportAssistantReplyFn(super.backend, this.ai);

  final MockAi ai;

  @override
  String get name => 'support-assistant-reply';

  String call(String userId, String question, {String? bookingId}) {
    final q = question.toLowerCase();
    final booking = bookingId == null ? null : db.bookings.get(bookingId);
    if (RegExp(r'unsafe|harass|emergency|hurt|injur|safety|scared').hasMatch(q)) {
      return 'I’m sorry. Your safety comes first. If you’re in danger, call 112 now. I’ve marked this as a safety report and a person from our team will reply within 15 minutes.';
    }
    if (booking != null) {
      final e = db.experiences.require(booking.experienceId);
      final slot = db.slots.require(booking.slotId);
      if (RegExp(r'refund|money back|cancel').hasMatch(q)) {
        final refunds = db.refunds.where((r) => r.bookingId == booking.id);
        if (refunds.isNotEmpty) {
          final r = refunds.first;
          return 'Your refund of ${Money.format(r.amountPaise)} for ${e.title} is ${r.status == RefundStatus.processed ? 'processed' : 'on its way'}. UPI refunds usually arrive within 2 working days; cards take 5–7.';
        }
        final until = slot.startsAt.subtract(Duration(hours: booking.cancellationHours));
        if (!booking.allowCancellation) {
          return 'The host of ${e.title} doesn’t allow cancellation${booking.allowDateChange && until.isAfter(now) ? ', but you can still change the date: open Bookings → your booking' : ''}. If something went wrong, tap “Talk to a person”.';
        }
        return until.isAfter(now)
            ? '${CancellationPolicy.freeUntil(until, now)} for ${e.title} (${booking.code}). Open Bookings → your booking → Cancel to see the exact amount.'
            : '${e.title} starts within ${CancellationPolicy.window(booking.cancellationHours)}, so it can’t be cancelled any more. If something went wrong, tap “Talk to a person”.';
      }
      if (RegExp(r'meet|where|location|address').hasMatch(q)) {
        return 'For ${e.title} on ${slot.startsAt.dayTime}, meet at: ${e.meetingPointName}. Open your ticket for directions.';
      }
      if (RegExp(r'friend|split|share|pay').hasMatch(q)) {
        final pending = db.paymentShares.where((s) => s.bookingId == booking.id && s.status == ShareStatus.pending).toList();
        if (pending.isNotEmpty) {
          return '${pending.map((s) => s.payerName.split(' ').first).join(' and ')} still need to pay for ${e.title}. Seats are held until ${booking.holdExpiresAt?.time ?? 'the hold ends'}. You can remind them or pay the rest from Trips.';
        }
        return 'Everyone has paid for ${e.title}. You’re all set!';
      }
    }
    final faq = ai.bestFaq(question, db.faqArticles.all);
    if (faq != null) {
      final plain = faq.bodyMd.replaceAll('**', '');
      return '$plain\n\n(From “${faq.title}”)';
    }
    return 'I’m not sure about that one. Tap “Talk to a person” and someone from our team will help.';
  }
}
