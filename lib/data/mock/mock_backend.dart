import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/result.dart';
import '../../domain/credits/credit_allocator.dart';
import '../../domain/discovery/ranking.dart';
import '../../domain/pricing/pricing_engine.dart';
import '../enums/enums.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../repositories/demo_repository.dart';
import '../repositories/experience_repository.dart';
import 'fault_injector.dart';
import 'mock_database.dart';
import 'mock_store.dart';
import 'seed/seed_builder.dart';
import 'session_store.dart';

/// Everything the mock repositories share: the database, the clock, the
/// fault injector and the current session. One instance per app run.
class MockBackend {
  MockBackend({required this.clock, MockStore? store, SessionStore? sessionStore, FaultSettings faults = const FaultSettings(), this.backgroundJobs = true})
    : db = MockDatabase(store: store ?? MemoryMockStore()),
      sessionStore = sessionStore ?? SessionStore(useSecureStorage: false),
      fault = FaultInjector(initial: faults);

  final MockDatabase db;
  final Clock clock;
  final FaultInjector fault;
  final SessionStore sessionStore;

  /// Runs expire-holds every 30 s etc. Off in unit tests.
  final bool backgroundJobs;

  AppSession? _session;
  final StreamController<AppSession?> _sessionController = StreamController<AppSession?>.broadcast();
  final List<Timer> _timers = <Timer>[];

  /// Registered by MockFunctions so timers and demo events can call them.
  Future<void> Function()? onTick;

  DateTime get now => clock.now();

  // ------------------------------------------------------------ lifecycle

  Future<void> init() async {
    final loaded = await db.load();
    if (!loaded) {
      seed();
      await db.flush();
    }
    _restoreDemoState();
    _session = await sessionStore.read();
    if (_session != null && !db.profiles.contains(_session!.userId)) _session = null;
    if (backgroundJobs) {
      _timers.add(Timer.periodic(const Duration(seconds: 30), (_) => unawaited(onTick?.call())));
    }
  }

  /// Builds seed data relative to the current clock.
  void seed() {
    final sw = Stopwatch()..start();
    db.clearAll(emit: false);
    SeedBuilder(db, now).build();
    db.meta['seeded_at'] = now.toIso8601String();
    debugPrint('MockBackend: seeded ${db.totalRows} rows in ${sw.elapsedMilliseconds} ms');
  }

  Future<void> resetData() async {
    await db.store.clear();
    if (clock is DemoClock) (clock as DemoClock).reset();
    seed();
    db.notifyAll();
    db.notify(<String>{'session', 'clock'});
    await db.flush();
  }

  void _restoreDemoState() {
    final f = db.meta['faults'];
    if (f is Map<String, dynamic>) fault.update(FaultSettings.fromJson(f));
    final offset = db.meta['clock_offset_ms'];
    if (offset is int && clock is DemoClock) (clock as DemoClock).offset = Duration(milliseconds: offset);
  }

  void saveDemoState() {
    db.meta['faults'] = fault.settings.toJson();
    if (clock is DemoClock) db.meta['clock_offset_ms'] = (clock as DemoClock).offset.inMilliseconds;
    db.markMetaChanged();
  }

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    db.dispose();
    fault.dispose();
    unawaited(_sessionController.close());
  }

  // -------------------------------------------------------------- session

  AppSession? get session => _session;
  Stream<AppSession?> get sessionChanges => _sessionController.stream;

  Future<void> setSession(AppSession? s) async {
    _session = s;
    _sessionController.add(s);
    db.notify(<String>{'session'});
    await sessionStore.write(s);
  }

  /// Current user id or throws an unauthorized failure.
  String get meId {
    final s = _session;
    if (s == null) throw const AppFailure.unauthorized();
    return s.userId;
  }

  String? get meIdOrNull => _session?.userId;

  Set<AppRole> rolesOf(String userId) => db.userRoles.where((r) => r.userId == userId).map((r) => r.role).toSet();

  Host? get myHost {
    final id = meIdOrNull;
    if (id == null) return null;
    return db.hosts.firstWhere((h) => h.userId == id);
  }

  // ------------------------------------------------------------ plumbing

  /// Wraps a repository call with latency + faults.
  Future<AppResult<T>> run<T>(FutureOr<T> Function() body, {bool latency = true}) => fault.run<T>(() async => AppResult<T>.ok(await body()), latency: latency);

  /// A stream that recomputes whenever any of [tables] (or the session or
  /// the clock) changes. Streams read the local cache, so they keep working
  /// offline.
  Stream<T> watch<T>(Set<String> tables, T Function() compute) {
    final topics = <String>{...tables, 'session', 'clock'};
    late StreamController<T> controller;
    StreamSubscription<void>? sub;
    void emit() {
      try {
        controller.add(compute());
      } on Object catch (e, st) {
        controller.addError(e is AppFailure ? e : const AppFailure.server(), st);
      }
    }

    controller = StreamController<T>(
      onListen: () {
        scheduleMicrotask(emit);
        sub = db.changesOf(topics).listen((_) => emit());
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  void clockChanged() {
    saveDemoState();
    db.notify(<String>{'clock'});
  }

  // ======================================================================
  // Shared queries (joins used by many repositories)

  int configInt(String key, int fallback) {
    final v = db.appConfig.get(key)?.value;
    return v is int ? v : (v is num ? v.toInt() : fallback);
  }

  /// Ranking weights saved on the admin Home and ranking page, else defaults.
  RankingWeights get rankingWeights {
    final v = db.appConfig.get('ranking_weights')?.value;
    return RankingWeights.fromJson(v is Map ? Map<String, dynamic>.from(v) : null);
  }

  String configString(String key, String fallback) {
    final v = db.appConfig.get(key)?.value;
    return v is String ? v : fallback;
  }

  /// What customers see: live listings, and listings whose edit is in review
  /// shown as their live version.
  Experience? visibleExperience(Experience e) {
    if (e.status == ExperienceStatus.live) return e;
    if (e.status == ExperienceStatus.inReview && e.liveVersionId != null) {
      final v = db.experienceVersions.get(e.liveVersionId!);
      if (v == null) return null;
      return Experience.fromJson(v.snapshot).copyWith(status: ExperienceStatus.live);
    }
    return null;
  }

  List<Experience> visibleExperiences({String? cityId}) => <Experience>[
    for (final e in db.experiences.all)
      if (cityId == null || e.cityId == cityId) ?visibleExperience(e),
  ];

  Experience? experienceByIdOrSlug(String idOrSlug) => db.experiences.get(idOrSlug) ?? db.experiences.firstWhere((e) => e.slug == idOrSlug);

  String coverImage(String experienceId) {
    final photos = db.experiencePhotos.where((p) => p.experienceId == experienceId)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return photos.isEmpty ? '' : photos.first.url;
  }

  List<ExperiencePhoto> photos(String experienceId) =>
      db.experiencePhotos.where((p) => p.experienceId == experienceId).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  SlotDiscount? activeDeal(String slotId, [DateTime? at]) {
    final t = at ?? now;
    return db.slotDiscounts.firstWhere((d) => d.slotId == slotId && PricingEngine.dealActive(d, t));
  }

  /// [forUser] (the signed-in user by default) also sees the seats we hold
  /// for them from the waitlist.
  SlotVm slotVm(Slot s, {String? forUser}) {
    final user = forUser ?? meIdOrNull;
    final offer = user == null ? null : waitlistOffer(user, s.id);
    return SlotVm(slot: s, deal: activeDeal(s.id), heldForYou: offer?.seats ?? 0, heldForYouUntil: offer?.offerExpiresAt);
  }

  /// A live waitlist offer, if there is one.
  Waitlist? waitlistOffer(String userId, String slotId) =>
      db.waitlist.firstWhere((w) => w.slotId == slotId && w.userId == userId && w.status == WaitlistStatus.offered && w.offerExpiresAt!.isAfter(now));

  /// Upcoming bookable sessions (not cancelled, starting after now).
  List<SlotVm> upcomingSlots(String experienceId) {
    final list = db.slots.where((s) => s.experienceId == experienceId && s.startsAt.isAfter(now) && s.status != SlotStatus.cancelled).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return list.map(slotVm).toList();
  }

  SlotVm? nextOpenSlot(String experienceId) {
    for (final s in upcomingSlots(experienceId)) {
      if (!s.isFull) return s;
    }
    return null;
  }

  Set<String> wishlistIds() {
    final me = meIdOrNull;
    if (me == null) return const <String>{};
    return db.wishlists.where((w) => w.userId == me).map((w) => w.experienceId).toSet();
  }

  String? questNameFor(String experienceId) {
    final items = db.questItems.where((q) => q.experienceId == experienceId);
    for (final i in items) {
      final q = db.quests.get(i.questId);
      if (q != null && q.isActive && q.endsAt.isAfter(now)) return q.name;
    }
    return null;
  }

  ExperienceCardVm cardVm(Experience e, {SlotVm? slot, Set<String>? wishlist}) {
    final category = db.categories.require(e.categoryId);
    final city = db.cities.require(e.cityId);
    final host = db.hosts.require(e.hostId);
    return ExperienceCardVm(
      experience: e,
      category: category,
      city: city,
      hostName: host.displayName,
      coverImage: coverImage(e.id),
      nextSlot: slot ?? nextOpenSlot(e.id),
      questName: questNameFor(e.id),
      isWishlisted: (wishlist ?? wishlistIds()).contains(e.id),
      isNew: RankingRules.isNew(e.createdAt, now),
    );
  }

  Map<int, int> ratingDistribution(String experienceId) {
    final out = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in db.reviews.where((r) => r.experienceId == experienceId)) {
      out[r.rating] = (out[r.rating] ?? 0) + 1;
    }
    return out;
  }

  /// Either of them blocked the other.
  bool blockedBetween(String a, String b) => db.blocks.contains('$a|$b') || db.blocks.contains('$b|$a');

  /// Mine, my guests' (as a host), or a trip group I'm in.
  bool canSeeConversation(String id) {
    final c = db.conversations.get(id);
    final me = meIdOrNull;
    if (c == null || me == null) return false;
    if (c.userId == me || (c.hostId != null && c.hostId == myHost?.id)) return true;
    final m = db.conversationMembers.get('$id|$me');
    return m != null && m.leftAt == null;
  }

  /// What other people see: a host's listing name, never their surname.
  String publicName(String userId) => db.hosts.firstWhere((h) => h.userId == userId)?.shortName ?? displayName(userId);

  String displayName(String userId) => db.profiles.get(userId)?.fullName ?? 'Guest';

  ReviewVm reviewVm(Review r) {
    final me = meIdOrNull;
    final author = db.profiles.get(r.userId);
    final name = r.showName ? (author?.fullName ?? 'Guest') : 'Elsewhrr guest';
    return ReviewVm(
      review: r,
      authorName: name,
      authorAvatar: r.showName ? author?.avatarUrl : null,
      votedHelpful: me != null && db.reviewVotes.contains('${r.id}|$me'),
    );
  }

  ExperienceDetailVm detailVm(Experience raw) {
    final e = visibleExperience(raw) ?? raw;
    final host = db.hosts.require(e.hostId);
    final reviews = db.reviews.where((r) => r.experienceId == e.id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final questIds = db.questItems.where((q) => q.experienceId == e.id).map((q) => q.questId).toSet();
    return ExperienceDetailVm(
      experience: e,
      category: db.categories.require(e.categoryId),
      city: db.cities.require(e.cityId),
      host: host,
      hostProfile: db.profiles.require(host.userId),
      photos: photos(e.id),
      slots: upcomingSlots(e.id),
      reviewsPreview: reviews.take(3).map(reviewVm).toList(),
      ratingDistribution: ratingDistribution(e.id),
      neighbourhoodName: e.neighbourhoodId == null ? null : db.neighbourhoods.get(e.neighbourhoodId!)?.name,
      quests: <Quest>[for (final id in questIds) ?db.quests.get(id)],
      isWishlisted: wishlistIds().contains(e.id),
    );
  }

  HostOfferVm? _offer(Booking b) {
    final c = db.bookingChanges.firstWhere((c) => c.bookingId == b.id && c.byHost && c.appliedAt == null && c.holdExpiresAt != null);
    if (c == null) return null;
    return HostOfferVm(slot: db.slots.require(c.toSlotId), until: c.holdExpiresAt!, reason: db.slots.require(c.fromSlotId).cancelReason ?? 'Session cancelled');
  }

  BookingDetailVm bookingVm(Booking b) {
    final e = db.experiences.require(b.experienceId);
    final host = db.hosts.require(b.hostId);
    return BookingDetailVm(
      booking: b,
      experience: e,
      slot: db.slots.require(b.slotId),
      host: host,
      hostProfile: db.profiles.require(host.userId),
      coverImage: coverImage(e.id),
      guests: db.bookingGuests.where((g) => g.bookingId == b.id).toList()..sort((a, c) => (c.isOrganiser ? 1 : 0).compareTo(a.isOrganiser ? 1 : 0)),
      shares: db.paymentShares.where((s) => s.bookingId == b.id).toList()
        ..sort((a, c) => (a.paymentLinkUrl == null ? 0 : 1).compareTo(c.paymentLinkUrl == null ? 0 : 1)),
      payments: db.payments.where((p) => p.bookingId == b.id).toList()..sort((a, c) => a.createdAt.compareTo(c.createdAt)),
      refunds: db.refunds.where((r) => r.bookingId == b.id).toList(),
      promoCode: b.promoCodeId == null ? null : db.promoCodes.get(b.promoCodeId!)?.code,
      hasReview: db.reviews.firstWhere((r) => r.bookingId == b.id) != null,
      offer: _offer(b),
    );
  }

  Booking? bookingByIdOrCode(String idOrCode) => db.bookings.get(idOrCode) ?? db.bookings.firstWhere((b) => b.code == idOrCode);

  List<CreditLedger> ledgerOf(String userId) => db.creditLedger.where((c) => c.userId == userId);

  int creditBalance(String userId) => CreditAllocator.balance(ledgerOf(userId), now);

  /// Completed bookings with the user checked in.
  List<Booking> completedBookingsOf(String userId) => db.bookings.where((b) => b.userId == userId && b.status == BookingStatus.completed);

  QuestProgressVm questVm(Quest q, String? userId) {
    final items = (db.questItems.where(
      (i) => i.questId == q.id,
    )..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))).map((i) => db.experiences.get(i.experienceId)).whereType<Experience>().toList();
    final progress = userId == null ? null : db.userQuestProgress.get('$userId|${q.id}');
    final target = q.rule == QuestRule.all ? items.length : q.requiredCount;
    return QuestProgressVm(
      quest: q,
      badge: db.badges.require(q.badgeId),
      items: items,
      completedIds: progress?.completedExperienceIds ?? const <String>[],
      target: target,
      completedAt: progress?.completedAt,
      rewardCode: q.rewardPromoId == null ? null : db.promoCodes.get(q.rewardPromoId!)?.code,
      cityName: db.cities.get(q.cityId)?.name,
      covers: <String, String>{for (final e in items) e.id: coverImage(e.id)},
    );
  }

  /// "Sat 20 Dec · 6:00 am" helper for notifications.
  String when(DateTime t) => t.dayTime;
}
