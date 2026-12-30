import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/result.dart';
import '../../domain/commission/host_link.dart';
import '../../domain/credits/credit_allocator.dart';
import '../../domain/discovery/ranking.dart';
import '../../domain/pricing/pricing_engine.dart';
import '../enums/enums.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../repositories/config_repository.dart';
import '../repositories/demo_repository.dart';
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

  Map<String, dynamic> get _homeOffers => Map<String, dynamic>.from((db.appConfig.get('home_offers')?.value as Map?) ?? const <String, dynamic>{});

  /// "Offers for you" on Home, chosen in the admin panel. Everything shows
  /// until it's hidden.
  bool promoOnHome(String id) => !((_homeOffers['hidden_promo_ids'] as List?) ?? const <dynamic>[]).contains(id);
  bool get dealsOnHome => (_homeOffers['show_deals'] as bool?) ?? true;

  void setPromoOnHome(String id, bool on) {
    final hidden = <String>{...((_homeOffers['hidden_promo_ids'] as List?) ?? const <dynamic>[]).cast<String>()};
    on ? hidden.remove(id) : hidden.add(id);
    _saveHomeOffers(<String, dynamic>{..._homeOffers, 'hidden_promo_ids': hidden.toList()});
  }

  /// Bank and card offers are shown openly; other codes are scratch cards.
  bool isCardOffer(String id) => ((_homeOffers['card_offer_ids'] as List?) ?? const <dynamic>[]).contains(id);

  void setCardOffer(String id, bool on) {
    final ids = <String>{...((_homeOffers['card_offer_ids'] as List?) ?? const <dynamic>[]).cast<String>()};
    on ? ids.add(id) : ids.remove(id);
    _saveHomeOffers(<String, dynamic>{..._homeOffers, 'card_offer_ids': ids.toList()});
  }

  /// Scratch cards as a whole. While off, unscratched cards are hidden.
  bool get scratchCardsOn => (_homeOffers['show_scratch_cards'] as bool?) ?? true;
  void setScratchCardsOn(bool on) => _saveHomeOffers(<String, dynamic>{..._homeOffers, 'show_scratch_cards': on});

  Map<String, dynamic> get _seeAllImages => Map<String, dynamic>.from((db.appConfig.get('see_all_images')?.value as Map?) ?? const <String, dynamic>{});

  Map<SeeAllRow, List<String>> get seeAllImages => <SeeAllRow, List<String>>{
    for (final r in SeeAllRow.values)
      if (_seeAllImages[r.name] case final List<dynamic> urls when urls.isNotEmpty) r: urls.cast<String>(),
  };

  void setSeeAllImages(SeeAllRow row, List<String> urls) =>
      db.appConfig.put(AppConfig(key: 'see_all_images', value: <String, dynamic>{..._seeAllImages, row.name: urls}, updatedAt: now));

  /// New accounts that haven't seen the product tour.
  bool tourDue(String userId) => ((db.meta['tour_due'] as List<dynamic>?) ?? const <dynamic>[]).contains(userId);

  void setTourDue(String userId, bool due) {
    final ids = <String>{...((db.meta['tour_due'] as List<dynamic>?) ?? const <dynamic>[]).cast<String>()};
    due ? ids.add(userId) : ids.remove(userId);
    db.meta['tour_due'] = ids.toList();
    db.markMetaChanged();
    db.notify(<String>{'tour'});
  }

  void setDealsOnHome(bool on) => _saveHomeOffers(<String, dynamic>{..._homeOffers, 'show_deals': on});

  void _saveHomeOffers(Map<String, dynamic> v) => db.appConfig.put(AppConfig(key: 'home_offers', value: v, updatedAt: now));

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

  SlotVm slotVm(Slot s) => SlotVm(slot: s, deal: activeDeal(s.id));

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

  /// A code given to one person works only for them.
  bool canUsePromo(PromoCode p, String userId) =>
      !p.requiresEntitlement || db.userAreaStamps.where((s) => s.userId == userId && s.rewardPromoId == p.id).isNotEmpty;

  // ------------------------------------------------------------ host links

  bool get hostLinksOn => ((db.appConfig.get('host_links')?.value as Map?)?['on'] as bool?) ?? true;
  void setHostLinksOn(bool on) => db.appConfig.put(AppConfig(key: 'host_links', value: <String, dynamic>{'on': on}, updatedAt: now));

  /// Paid for something before, even if it was cancelled later.
  bool hasBookedBefore(String userId, {String? except}) =>
      db.bookings.firstWhere((b) => b.userId == userId && b.id != except && b.status != BookingStatus.pendingPayment && b.status != BookingStatus.expired) !=
      null;

  bool hostLinkApplies(String userId, String hostId, {String? exceptBooking}) {
    final p = db.profiles.require(userId);
    return HostLink.applies(
      on: hostLinksOn,
      hostId: hostId,
      joinedViaHostId: p.joinedViaHostId,
      openedAt: p.hostLinkOpenedAt,
      phoneVerified: p.phoneE164 != null,
      hasBookedBefore: hasBookedBefore(userId, except: exceptBooking),
      now: now,
    );
  }

  /// Commission and host share when a booking is worth [base] to the host.
  /// From the host's link it's what Razorpay took on every payment so far.
  ({int commission, int hostShare}) commissionOn(Booking b, int base) {
    if (!b.viaHostLink) {
      final c = PricingEngine.commission(base, b.commissionRateBps);
      return (commission: c, hostShare: PricingEngine.hostShare(base, c));
    }
    final paid = db.payments.where(
      (p) => p.bookingId == b.id && (p.status == PaymentStatus.captured || p.status == PaymentStatus.partiallyRefunded) && p.gatewayFeePaise != null,
    );
    if (paid.isEmpty) {
      final f = HostLink.standardFee(base);
      return HostLink.split(base, fee: f.fee, tax: f.tax);
    }
    return HostLink.split(base, fee: paid.fold<int>(0, (a, p) => a + p.gatewayFeePaise!), tax: paid.fold<int>(0, (a, p) => a + (p.gatewayTaxPaise ?? 0)));
  }

  /// What the usual rate would have earned on a booking from a host's link.
  int commissionGivenUp(Booking b) =>
      b.viaHostLink ? PricingEngine.commission(b.commissionBasePaise, db.commissionRules.require(b.commissionVersionId).rateBps) : 0;

  /// What a promo code has given away: used, plus held by bookings still
  /// waiting to be paid.
  int promoGiven(String promoId) {
    final used = db.promoRedemptions.where((r) => r.promoCodeId == promoId).fold<int>(0, (a, r) => a + r.discountPaise);
    final held = db.bookings
        .where(
          (b) =>
              b.promoCodeId == promoId &&
              (b.status == BookingStatus.pendingPayment || b.status == BookingStatus.awaitingFriends) &&
              db.promoRedemptions.firstWhere((r) => r.bookingId == b.id) == null,
        )
        .fold<int>(0, (a, b) => a + b.promoDiscountPaise);
    return used + held;
  }

  /// Open on the map: not held back by an admin, and with an activity that can
  /// be done all year. How many it takes is set in the admin panel.
  bool areaIsOpen(Area a) {
    if (a.status != AreaState.live) return false;
    final rules = db.appConfig.require('passport_rules').value as Map;
    final yearRound = db.areaQuests.where((q) => q.areaId == a.id && q.isLive && q.kind != AreaQuestKind.seasonal).length;
    return yearRound >= (rules['min_non_seasonal_to_go_live'] as int);
  }

  /// The Passport area a listing counts toward, if it's one of its quests.
  Area? areaFor(String experienceId) {
    for (final q in db.areaQuests.where((q) => q.isLive && q.experienceId == experienceId)) {
      final a = db.areas.require(q.areaId);
      if (areaIsOpen(a)) return a;
    }
    return null;
  }

  ExperienceCardVm cardVm(Experience e, {SlotVm? slot, Set<String>? wishlist}) {
    final category = db.categories.require(e.categoryId);
    final city = db.cities.require(e.cityId);
    final host = db.hosts.require(e.hostId);
    final urls = <String>[for (final p in photos(e.id)) p.url];
    return ExperienceCardVm(
      experience: e,
      category: category,
      city: city,
      hostName: host.displayName,
      coverImage: urls.firstOrNull ?? '',
      photoUrls: urls,
      nextSlot: slot ?? nextOpenSlot(e.id),
      areaName: areaFor(e.id)?.shortName,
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
    final popular = db.experiences
        .where((x) => x.cityId == e.cityId && visibleExperience(x) != null)
        .fold<Experience?>(null, (best, x) => best == null || x.ratingCount > best.ratingCount ? x : best);
    final reviews = db.reviews.where((r) => r.experienceId == e.id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final hostActivities = db.experiences.where((x) => x.hostId == e.hostId && x.id != e.id && visibleExperience(x) != null).map((x) => cardVm(x)).toList()
      ..sort((a, b) => a.experience.title.compareTo(b.experience.title));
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
      hostActivities: hostActivities,
      neighbourhoodName: e.neighbourhoodId == null ? null : db.neighbourhoods.get(e.neighbourhoodId!)?.name,
      area: areaFor(e.id),
      isWishlisted: wishlistIds().contains(e.id),
      isPopular: popular?.id == e.id,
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

  /// "Sat 20 Dec · 6:00 am" helper for notifications.
  String when(DateTime t) => t.dayTime;
}
