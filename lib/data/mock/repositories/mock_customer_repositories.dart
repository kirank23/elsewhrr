import 'dart:async';
import 'dart:math';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../core/validators.dart';
import '../../../domain/discovery/listing_languages.dart';
import '../../../domain/discovery/mood.dart';
import '../../../domain/discovery/quick_filter.dart';
import '../../../domain/discovery/ranking.dart';
import '../../../domain/discovery/wrapped_window.dart';
import '../../../domain/gamification/level_rules.dart';
import '../../../domain/gamification/streak_rules.dart';
import '../../../domain/travel/meeting_spot.dart';
import '../../../domain/travel/travel_time.dart';
import '../../../features/passport/domain/area_progress.dart' show AreaProgress;
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/city_repository.dart';
import '../../repositories/experience_repository.dart';
import '../../repositories/profile_repository.dart';
import '../../repositories/slot_repository.dart';
import '../../repositories/wishlist_repository.dart';
import '../mock_ai.dart';
import '../mock_database.dart';
import '../seed/seed_text.dart';
import 'mock_repo.dart';

// ------------------------------------------------------------------ profile

class MockProfileRepository extends MockRepo implements ProfileRepository {
  MockProfileRepository(super.backend, super.fns);

  MeVm? _me() {
    final id = backend.meIdOrNull;
    if (id == null) return null;
    final p = db.profiles.get(id);
    if (p == null) return null;
    final levels = db.levels.all..sort((a, b) => a.minXp.compareTo(b.minXp));
    final progress = LevelRules.progress(p.xp, levels);
    return MeVm(
      profile: p,
      level: progress.current,
      nextLevel: progress.next,
      goldCount: db.userAreaStamps
          .where((s) => s.userId == id && s.tier == StampTier.gold)
          .length,
      tripsCompleted: db.bookingGuests
          .where((g) => g.userId == id && g.status == GuestStatus.checkedIn)
          .length,
      cityName: p.homeCityId == null
          ? 'Mumbai'
          : (db.cities.get(p.homeCityId!)?.name ?? 'Mumbai'),
      streakMonths: switch (db.streaks.get(id)) {
        null => 0,
        final s => StreakRules.displayMonths(
          StreakState(
            currentMonths: s.currentMonths,
            bestMonths: s.bestMonths,
            lastMonth: s.lastMonth,
            freezesLeft: s.freezesLeft,
          ),
          now,
        ),
      },
    );
  }

  @override
  Stream<MeVm?> watchMe() => watch(<String>{
    Tables.profiles,
    Tables.userAreaStamps,
    Tables.bookingGuests,
    Tables.levels,
    Tables.streaks,
  }, _me);

  @override
  Future<AppResult<Profile>> getProfile(String userId) =>
      run(() => db.profiles.get(userId) ?? (throw const AppFailure.notFound()));

  @override
  Future<AppResult<bool>> isUsernameAvailable(String username) => run(() {
    final u = username.trim().toLowerCase();
    return db.profiles.firstWhere(
          (p) => p.username.toLowerCase() == u && p.id != backend.meIdOrNull,
        ) ==
        null;
  });

  @override
  Future<AppResult<Profile>> completeSetup({
    required String fullName,
    required String cityId,
    required List<String> interests,
    bool dealAlerts = false,
  }) => run(() async {
    final err = Validators.name(fullName);
    if (err != null) throw AppFailure.validation(err);
    final p = db.profiles.require(me);
    var username = p.username;
    if (username.startsWith('wanderer_')) {
      final base = fullName
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z]+'), '.')
          .replaceAll(RegExp(r'^\.+|\.+$'), '');
      username = base.length < 3 ? username : base;
      var i = 2;
      while (db.profiles.firstWhere(
            (x) => x.username == username && x.id != p.id,
          ) !=
          null) {
        username = '$base${i++}';
      }
    }
    final next = p.copyWith(
      fullName: fullName.trim(),
      homeCityId: cityId,
      interests: interests,
      username: username,
      updatedAt: now,
    );
    db.profiles.put(next);
    final prefs =
        db.notificationPreferences.get(p.id) ??
        NotificationPreference(userId: p.id);
    db.notificationPreferences.put(prefs.copyWith(deals: dealAlerts));
    db.consents.put(
      Consent(
        userId: p.id,
        key: 'marketing',
        granted: dealAlerts,
        updatedAt: now,
      ),
    );
    db.meta['selected_city:${p.id}'] = cityId;
    db.markMetaChanged();
    db.notify(<String>{'city'});
    final s = backend.session;
    if (s != null)
      await backend.setSession(s.copyWith(needsProfileSetup: false));
    return next;
  });

  @override
  Future<AppResult<Profile>> update({
    String? fullName,
    String? username,
    String? about,
    String? email,
    String? avatarUrl,
    List<String>? interests,
    String? homeCityId,
    String? languageCode,
    String? displayCurrency,
    bool? findableByPhone,
    bool? showOnLeaderboards,
    bool? friendsCanSeeTrips,
  }) => run(() {
    final p = db.profiles.require(me);
    if (fullName != null) {
      final e = Validators.name(fullName);
      if (e != null) throw AppFailure.validation(e);
    }
    if (username != null && username != p.username) {
      final e = Validators.username(username);
      if (e != null) throw AppFailure.validation(e);
      if (db.profiles.firstWhere(
            (x) => x.username == username && x.id != p.id,
          ) !=
          null) {
        throw const AppFailure.conflict(
          'That username is taken.',
          code: 'username_taken',
        );
      }
    }
    if (email != null && email.isNotEmpty) {
      final e = Validators.email(email);
      if (e != null) throw AppFailure.validation(e);
    }
    final next = p.copyWith(
      fullName: fullName?.trim() ?? p.fullName,
      username: username ?? p.username,
      about: about ?? p.about,
      email: email == null ? p.email : (email.isEmpty ? null : email),
      avatarUrl: avatarUrl ?? p.avatarUrl,
      interests: interests ?? p.interests,
      homeCityId: homeCityId ?? p.homeCityId,
      languageCode: languageCode ?? p.languageCode,
      displayCurrency: displayCurrency ?? p.displayCurrency,
      findableByPhone: findableByPhone ?? p.findableByPhone,
      showOnLeaderboards: showOnLeaderboards ?? p.showOnLeaderboards,
      friendsCanSeeTrips: friendsCanSeeTrips ?? p.friendsCanSeeTrips,
      updatedAt: now,
    );
    db.profiles.put(next);
    return next;
  });

  @override
  Future<AppResult<Profile>> addPhone({
    required String phone,
    required String otp,
  }) => run(() async {
    if (db.profiles.require(me).phoneE164 != null) {
      throw const AppFailure.validation(
        'Your phone number can’t be changed.',
        code: 'phone_locked',
      );
    }
    final err = Validators.phone(phone);
    if (err != null) throw AppFailure.validation(err);
    if (otp.trim() != '123456')
      throw const AppFailure.validation(
        'That code isn’t right.',
        code: 'otp_wrong',
      );
    final e164 = Validators.toE164(phone);
    if (db.profiles.firstWhere((p) => p.phoneE164 == e164 && p.id != me) !=
        null) {
      throw const AppFailure.conflict(
        'That number is already linked to another account.',
      );
    }
    final p = db.profiles.require(me).copyWith(phoneE164: e164, updatedAt: now);
    db.profiles.put(p);
    return p;
  });

  @override
  Stream<bool> watchTourDue() => watch(<String>{'tour', 'session'}, () {
    final id = backend.meIdOrNull;
    return id != null && backend.tourDue(id);
  });

  @override
  Future<void> setTourDue(bool due) async {
    final id = backend.meIdOrNull;
    if (id != null) backend.setTourDue(id, due);
  }

  @override
  Stream<List<EmergencyContact>> watchEmergencyContacts() => watch(
    <String>{Tables.emergencyContacts},
    () =>
        db.emergencyContacts.where((c) => c.userId == backend.meIdOrNull)
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  );

  @override
  Future<AppResult<EmergencyContact>> addEmergencyContact({
    required String name,
    required String phone,
    String? relation,
    bool shareTripPlans = true,
  }) => run(() {
    final ne = Validators.name(name);
    if (ne != null) throw AppFailure.validation(ne);
    final pe = Validators.phone(phone);
    if (pe != null) throw AppFailure.validation(pe);
    if (db.emergencyContacts.where((c) => c.userId == me).length >= 3)
      throw const AppFailure.validation(
        'You can add up to 3 emergency contacts.',
      );
    final c = EmergencyContact(
      id: Ids.uuid(),
      userId: me,
      name: name.trim(),
      phoneE164: Validators.toE164(phone),
      relation: relation,
      shareTripPlans: shareTripPlans,
      createdAt: now,
    );
    db.emergencyContacts.put(c);
    return c;
  });

  @override
  Future<AppResult<void>> removeEmergencyContact(String id) =>
      run(() => db.emergencyContacts.remove(id));

  @override
  Future<AppResult<void>> setShareTripPlans(String id, bool value) => run(
    () => db.emergencyContacts.update(
      id,
      (c) => c.copyWith(shareTripPlans: value),
    ),
    latency: false,
  );

  @override
  Stream<NotificationPreference?> watchNotificationPreferences() =>
      watch(<String>{Tables.notificationPreferences}, () {
        final id = backend.meIdOrNull;
        return id == null
            ? null
            : (db.notificationPreferences.get(id) ??
                  NotificationPreference(userId: id, deals: false));
      });

  @override
  Future<AppResult<void>> updateNotificationPreferences(
    NotificationPreference prefs,
  ) => run(
    () => db.notificationPreferences.put(prefs.copyWith(userId: me)),
    latency: false,
  );
}

// --------------------------------------------------------------------- city

class MockCityRepository extends MockRepo implements CityRepository {
  MockCityRepository(super.backend, super.fns);

  @override
  Future<AppResult<List<City>>> cities() => run(
    () =>
        db.cities.where((c) => c.isLive)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
  );

  @override
  Future<AppResult<List<Neighbourhood>>> neighbourhoods(String cityId) => run(
    () =>
        db.neighbourhoods.where((n) => n.cityId == cityId)
          ..sort((a, b) => a.name.compareTo(b.name)),
  );

  City _selected() {
    final id = backend.meIdOrNull;
    final chosen = id == null
        ? db.meta['selected_city']
        : (db.meta['selected_city:$id'] ?? db.profiles.get(id)?.homeCityId);
    final city = chosen is String ? db.cities.get(chosen) : null;
    if (city != null && city.isLive) return city;
    return (db.cities.where(
      (c) => c.isLive,
    )..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))).first;
  }

  @override
  Stream<City?> watchSelectedCity() =>
      watch(<String>{Tables.cities, 'city'}, _selected);

  @override
  Future<void> selectCity(String cityId) async {
    final id = backend.meIdOrNull;
    db.meta[id == null ? 'selected_city' : 'selected_city:$id'] = cityId;
    db.markMetaChanged();
    db.notify(<String>{'city'});
  }

  String get _locationKey => 'uses_location:${backend.meIdOrNull ?? 'visitor'}';

  @override
  Stream<bool> watchUsesLocation() => watch(<String>{
    'location',
    'session',
  }, () => db.meta[_locationKey] == true);

  @override
  Future<void> setUsesLocation(bool value) async {
    db.meta[_locationKey] = value;
    db.markMetaChanged();
    db.notify(<String>{'location'});
  }
}

// -------------------------------------------------------------- experiences

class MockExperienceRepository extends MockRepo
    implements ExperienceRepository {
  MockExperienceRepository(
    super.backend,
    super.fns, {
    this.ai = const MockAi(),
  });

  final MockAi ai;

  Set<String> _friendIds() {
    final me = backend.meIdOrNull;
    if (me == null) return const <String>{};
    return <String>{
      for (final f in db.friendships.all)
        if (f.userA == me) f.userB else if (f.userB == me) f.userA,
    };
  }

  /// Friends' first names with a confirmed booking on any upcoming session.
  List<String> _friendsGoing(String experienceId, Set<String> friends) {
    if (friends.isEmpty) return const <String>[];
    final names = <String>{};
    for (final b in db.bookings.where(
      (b) =>
          b.experienceId == experienceId &&
          (b.status == BookingStatus.confirmed ||
              b.status == BookingStatus.awaitingFriends),
    )) {
      if (!db.slots.require(b.slotId).startsAt.isAfter(now)) continue;
      for (final g in db.bookingGuests.where(
        (g) =>
            g.bookingId == b.id &&
            g.userId != null &&
            friends.contains(g.userId),
      )) {
        names.add(backend.displayName(g.userId!).split(' ').first);
      }
    }
    return names.toList();
  }

  ExperienceCardVm _card(
    Experience e, {
    SlotVm? slot,
    Set<String>? wishlist,
    Set<String>? friends,
  }) {
    final vm = backend.cardVm(e, slot: slot, wishlist: wishlist);
    final going = _friendsGoing(e.id, friends ?? _friendIds());
    if (going.isEmpty) return vm;
    return ExperienceCardVm(
      experience: vm.experience,
      category: vm.category,
      city: vm.city,
      hostName: vm.hostName,
      coverImage: vm.coverImage,
      nextSlot: vm.nextSlot,
      areaName: vm.areaName,
      isWishlisted: vm.isWishlisted,
      isNew: vm.isNew,
      friendsGoing: going,
    );
  }

  List<ExperienceCategory> _categories() =>
      db.categories.all..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<AppResult<List<ExperienceCategory>>> categories() => run(_categories);

  /// IST start of the current (or next) weekend and its end.
  (DateTime, DateTime) _weekend({bool next = false}) {
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    final wd = ist.weekday; // Mon 1 … Sun 7
    final daysToSat = wd >= DateTime.saturday
        ? (wd == DateTime.saturday ? 0 : -1)
        : DateTime.saturday - wd;
    var sat = today.add(Duration(days: daysToSat));
    if (next) sat = sat.add(const Duration(days: 7));
    final start = sat.isBefore(now) ? now : sat;
    return (start, sat.add(const Duration(days: 2)));
  }

  (DateTime, DateTime) _dealWindow(DealWindow w) {
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    return switch (w) {
      DealWindow.tonight => (now, today.add(const Duration(days: 1))),
      DealWindow.tomorrow => (
        today.add(const Duration(days: 1)),
        today.add(const Duration(days: 2)),
      ),
      DealWindow.weekend => _weekend(),
    };
  }

  SlotVm? _firstOpenIn(
    String experienceId,
    DateTime from,
    DateTime to, {
    bool dealOnly = false,
    Set<ExperienceTimeOfDay> timeOfDay = const <ExperienceTimeOfDay>{},
    int seats = 1,
  }) {
    for (final s in backend.upcomingSlots(experienceId)) {
      if (s.slot.startsAt.isBefore(from) ||
          !s.slot.startsAt.isBefore(to) ||
          s.isFull ||
          s.seatsLeft < seats)
        continue;
      if (dealOnly && !s.hasDeal) continue;
      if (timeOfDay.isNotEmpty && !_matchesTimeOfDay(s.slot.startsAt, timeOfDay)) continue;
      return s;
    }
    return null;
  }

  bool _matchesTimeOfDay(DateTime startsAt, Set<ExperienceTimeOfDay> times) {
    final hour = startsAt.ist.hour;
    final time = switch (hour) {
      < 5 => ExperienceTimeOfDay.night,
      < 12 => ExperienceTimeOfDay.morning,
      >= 12 && < 17 => ExperienceTimeOfDay.afternoon,
      >= 17 && < 21 => ExperienceTimeOfDay.evening,
      _ => ExperienceTimeOfDay.night,
    };
    return times.contains(time);
  }

  List<ExperienceCardVm> _deals(String cityId, DateTime from, DateTime to) {
    final wl = backend.wishlistIds();
    final friends = _friendIds();
    final out = <ExperienceCardVm>[];
    for (final e in backend.visibleExperiences(cityId: cityId)) {
      final s = _firstOpenIn(e.id, from, to, dealOnly: true);
      if (s != null) out.add(_card(e, slot: s, wishlist: wl, friends: friends));
    }
    out.sort(
      (a, b) => a.nextSlot!.slot.startsAt.compareTo(b.nextSlot!.slot.startsAt),
    );
    return out;
  }

  // ------------------------------------------------------------ discover()

  /// Friday 6 pm to Sunday midnight (IST), from now when it has started.
  (DateTime, DateTime) _nearWeekend() {
    final (_, to) = _weekend();
    final from = to.subtract(const Duration(hours: 54));
    return (from.isBefore(now) ? now : from, to);
  }

  /// Personal suggestions need an account and the privacy switch on.
  ViewerSignals _viewer() {
    final me = backend.meIdOrNull;
    if (me == null ||
        !(db.consents
                .firstWhere(
                  (c) =>
                      c.userId == me && c.key == 'personalised_recommendations',
                )
                ?.granted ??
            true)) {
      return const ViewerSignals();
    }
    String? category(String experienceId) =>
        db.experiences.get(experienceId)?.categoryId;
    return ViewerSignals(
      interests: <String>{...?db.profiles.get(me)?.interests},
      affinity: ViewerSignals.affinityOf(
        bookings: <(String, DateTime)>[
          for (final b in db.bookings.where(
            (b) =>
                b.userId == me &&
                (b.status == BookingStatus.confirmed ||
                    b.status == BookingStatus.completed),
          ))
            if (category(b.experienceId) case final c?) (c, b.createdAt),
        ],
        saves: <(String, DateTime)>[
          for (final w in db.wishlists.where((w) => w.userId == me))
            if (category(w.experienceId) case final c?) (c, w.createdAt),
        ],
        now: now,
      ),
    );
  }

  /// The most booked in the last 30 days. Empty unless [q] asks for them.
  Set<String> _trending(
    ExperienceQuery q,
    String? cityId, [
    Map<String, ListingSignals>? signals,
  ]) {
    if (!q.quick.contains(QuickFilter.trending)) return const <String>{};
    final all = signals ?? _signals(null);
    final booked =
        <ListingSignals>[
          for (final e in backend.visibleExperiences(cityId: cityId))
            if (all[e.id] case final s? when s.bookings30d > 0) s,
        ]..sort(
          (a, b) => b.bookings30d != a.bookings30d
              ? b.bookings30d.compareTo(a.bookings30d)
              : a.id.compareTo(b.id),
        );
    return <String>{
      for (final s in booked.take(QuickFilter.trendingCount)) s.id,
    };
  }

  Map<String, ListingSignals> _signals((double, double)? position) {
    final monthAgo = now.subtract(const Duration(days: 30));
    final soon = now.add(const Duration(days: 14));
    final booked = <String, int>{};
    for (final b in db.bookings.where(
      (b) =>
          b.createdAt.isAfter(monthAgo) &&
          (b.status == BookingStatus.confirmed ||
              b.status == BookingStatus.completed),
    )) {
      booked[b.experienceId] = (booked[b.experienceId] ?? 0) + 1;
    }
    final saved = <String, int>{};
    for (final w in db.wishlists.where((w) => w.createdAt.isAfter(monthAgo))) {
      saved[w.experienceId] = (saved[w.experienceId] ?? 0) + 1;
    }
    final seats = <String, int>{};
    for (final s in db.slots.where(
      (s) =>
          s.status == SlotStatus.open &&
          s.startsAt.isAfter(now) &&
          s.startsAt.isBefore(soon),
    )) {
      seats[s.experienceId] =
          (seats[s.experienceId] ?? 0) +
          max(0, s.capacity - s.seatsBooked - s.seatsHeld);
    }
    return <String, ListingSignals>{
      for (final e in backend.visibleExperiences())
        e.id: () {
          final h = db.hosts.require(e.hostId);
          return ListingSignals(
            id: e.id,
            hostId: e.hostId,
            categoryId: e.categoryId,
            createdAt: e.createdAt,
            ratingAvg: e.ratingAvg,
            ratingCount: e.ratingCount,
            bookings30d: booked[e.id] ?? 0,
            saves30d: saved[e.id] ?? 0,
            cancellationBps: h.cancellationRateBps,
            responseMinutes: h.responseMinutesAvg,
            isStarHost: h.isStarHost,
            seats14d: seats[e.id] ?? 0,
            km: position == null || e.isMystery || !_placed(e)
                ? null
                : DiscoveryRanking.kmBetween(
                    position.$1,
                    position.$2,
                    e.meetingLat,
                    e.meetingLng,
                  ),
          );
        }(),
    };
  }

  DiscoverPage _discover(
    DiscoverRequest r, {
    String? cursor,
    int limit = RankingRules.pageSize,
  }) {
    final wl = backend.wishlistIds();
    final friends = _friendIds();
    final myHostId = backend.myHost?.id;
    final viewer = _viewer();
    final signals = _signals(r.position);
    final questIds = r.rail == DiscoverRail.quest
        ? _bookable(r.cityId, areaSlug: r.areaSlug)
        : const <String>{};
    final (wkFrom, wkTo) = _nearWeekend();
    final trending = _trending(r.filters, r.cityId, signals);

    final cards = <String, ExperienceCardVm>{};
    for (final e in backend.visibleExperiences(cityId: r.cityId)) {
      // Nobody is shown their own listing.
      if (e.hostId == myHostId) continue;
      final s = signals[e.id]!;
      if (r.rail == DiscoverRail.trending && s.bookings30d == 0) continue;
      if (r.rail == DiscoverRail.quest && !questIds.contains(e.id)) continue;
      var f = r.filters.copyWith(text: '');
      if (r.rail == DiscoverRail.nearWeekend) {
        if (s.km != null && s.km! > RankingRules.nearKm) continue;
        final from = f.from == null || f.from!.isBefore(wkFrom)
            ? wkFrom
            : f.from!;
        final to = f.to == null || f.to!.isAfter(wkTo) ? wkTo : f.to!;
        f = f.copyWith(from: () => from, to: () => to);
      }
      final card = _match(e, f, wl, friends, trending: trending);
      if (card != null) cards[e.id] = card;
    }

    final ranked = DiscoveryRanking.rank(
      r.rail,
      <ListingSignals>[for (final id in cards.keys) signals[id]!],
      base: DiscoveryRanking.baseScores(
        signals.values,
        now,
        weights: backend.rankingWeights,
      ),
      viewer: viewer,
      now: now,
      weights: backend.rankingWeights,
    );
    if (r.sort != DiscoverSort.recommended) {
      double key(RankedListing x) => switch (r.sort) {
        DiscoverSort.nearest => -(signals[x.id]!.km ?? 1e6),
        DiscoverSort.price => -cards[x.id]!.pricePaise.toDouble(),
        DiscoverSort.rating => cards[x.id]!.experience.ratingAvg,
        DiscoverSort.recommended => x.score,
      };
      final sorted =
          <RankedListing>[
            for (final x in ranked) RankedListing(x.id, key(x), x.reason),
          ]..sort(
            (a, b) => b.score != a.score
                ? b.score.compareTo(a.score)
                : b.id.compareTo(a.id),
          );
      ranked
        ..clear()
        ..addAll(sorted);
    }
    final (page, next) = DiscoveryRanking.page(
      ranked,
      cursor: cursor,
      limit: limit,
    );
    DiscoverItem item(ExperienceCardVm card, String? reason) => DiscoverItem(
      card: card,
      reason: reason,
      distanceKm: signals[card.experience.id]!.km,
      neighbourhood: card.experience.neighbourhoodId == null
          ? null
          : db.neighbourhoods.get(card.experience.neighbourhoodId!)?.name,
      dateSelected: r.filters.from != null || r.filters.to != null,
      contextTag: switch (r.rail) {
        DiscoverRail.trending => 'Trending',
        DiscoverRail.forYou => 'For you',
        _ => null,
      },
    );

    return DiscoverPage(
      items: <DiscoverItem>[for (final x in page) item(cards[x.id]!, x.reason)],
      nextCursor: next,
    );
  }

  @override
  Future<AppResult<DiscoverPage>> discover(
    DiscoverRequest request, {
    String? cursor,
  }) => run(() => _discover(request, cursor: cursor));

  /// Listings whose Passport quest this person hasn't done yet.
  Set<String> _bookable(String cityId, {String? areaSlug}) {
    final areas = <String>{
      for (final a in db.areas.where(
        (a) => a.cityId == cityId && (areaSlug == null || a.slug == areaSlug),
      ))
        if (backend.areaIsOpen(a)) a.id,
    };
    return <String>{
      for (final q in db.areaQuests.where(
        (q) => q.isLive && areas.contains(q.areaId),
      ))
        if (!db.userAreaQuestCompletions.contains(
          '${backend.meIdOrNull}|${q.id}',
        ))
          ?q.experienceId,
    };
  }

  /// The area nearest its next stamp that still has something to book.
  AreaNudgeVm? _areaNudge(String cityId, int Function(String slug) count) {
    final id = backend.meIdOrNull;
    final open =
        <(Area, AreaProgress)>[
          for (final a in db.areas.where((a) => a.cityId == cityId))
            if (fns.passport.progress(id, a) case final p
                when p.isLive && !p.isGold)
              (a, p),
        ]..sort(
          (a, b) => a.$2.completed != b.$2.completed
              ? b.$2.completed.compareTo(a.$2.completed)
              : a.$1.sortOrder.compareTo(b.$1.sortOrder),
        );
    for (final (a, p) in open) {
      final n = count(a.slug);
      if (n == 0) continue;
      return AreaNudgeVm(
        slug: a.slug,
        name: a.shortName,
        done: p.completed,
        goldAt: p.rules.goldAt,
        toNext: p.toNext,
        next: p.next!.label,
        listings: n,
      );
    }
    return null;
  }

  WrappedVm? _wrapped() {
    final me = backend.meIdOrNull;
    final start = WrappedWindow.monthFor(now);
    if (me == null || start == null) return null;
    final end = fromIst(start.ist.year, start.ist.month + 1, 1);
    final trips = <(DateTime, String?)>[
      for (final b in db.bookings.where(
        (b) => b.userId == me && b.status == BookingStatus.completed,
      ))
        if (db.slots.require(b.slotId).startsAt case final at
            when !at.isBefore(start) && at.isBefore(end))
          (at, db.experiences.get(b.experienceId)?.neighbourhoodId),
    ];
    if (trips.isEmpty) return null;
    return WrappedVm(
      month: start,
      trips: trips.length,
      neighbourhoods: <String>{for (final t in trips) ?t.$2}.length,
      sunrises: trips
          .where((t) => t.$1.ist.hour >= 4 && t.$1.ist.hour < 7)
          .length,
    );
  }

  @override
  Future<AppResult<HomeFeed>> homeFeed(String cityId) => run(() {
    DiscoverPage row(DiscoverRail rail, {int limit = 10, String? areaSlug}) =>
        _discover(
          DiscoverRequest(rail: rail, cityId: cityId, areaSlug: areaSlug),
          limit: limit,
        );
    final personalised = !_viewer().isEmpty;
    final nudge = _areaNudge(
      cityId,
      (slug) => row(
        DiscoverRail.quest,
        areaSlug: slug,
        limit: RankingRules.pageSizeMax,
      ).items.length,
    );
    final mystery = backend
        .visibleExperiences(cityId: cityId)
        .where((e) => e.isMystery)
        .firstOrNull;
    return HomeFeed(
      city: db.cities.require(cityId),
      weekend: _swipeCards(
        DiscoverRequest(rail: DiscoverRail.nearWeekend, cityId: cityId),
      ),
      picked: row(personalised ? DiscoverRail.forYou : DiscoverRail.trending)
          .items,
      personalised: personalised,
      bestDealPercent: !backend.dealsOnHome
          ? null
          : _deals(cityId, now, now.add(const Duration(hours: 72)))
                .map((c) => c.percentOff)
                .nonNulls
                .fold<int?>(null, (a, p) => max(a ?? 0, p)),
      areaNudge: nudge,
      mystery: mystery == null ? null : _mystery(mystery),
      wrapped: _wrapped(),
    );
  });

  List<WeekendCardVm> _swipeCards(DiscoverRequest request) {
    final friends = _friendIds();
    return <WeekendCardVm>[
      for (final i in _discover(request, limit: RankingRules.pageSizeMax).items)
        // The mystery has its own card.
        if (!i.card.experience.isMystery)
          WeekendCardVm(
            card: i.card,
            going: _going(i.card.nextSlot!.slot, friends),
          ),
    ];
  }

  @override
  Future<AppResult<List<WeekendCardVm>>> swipeCards(DiscoverRequest request) =>
      run(() => _swipeCards(request));

  String get _skipsKey => 'swipe_skips:${backend.meIdOrNull ?? 'visitor'}';

  /// Listing id to when it was skipped, without the ones that have run out.
  Map<String, String> get _skips => <String, String>{
    if (db.meta[_skipsKey] case final Map<dynamic, dynamic> m)
      for (final MapEntry<dynamic, dynamic>(:key, :value) in m.entries)
        if (now.difference(DateTime.parse('$value')) < skipLasts)
          '$key': '$value',
  };

  @override
  Future<AppResult<Set<String>>> skips() => run(() => _skips.keys.toSet());

  @override
  Future<AppResult<void>> setSkipped(
    Set<String> experienceIds, {
    required bool skipped,
  }) => run(() {
    final at = now.toIso8601String();
    db.meta[_skipsKey] = <String, String>{
      for (final e in _skips.entries)
        if (!experienceIds.contains(e.key)) e.key: e.value,
      if (skipped)
        for (final id in experienceIds) id: at,
    };
    db.markMetaChanged();
  });

  GoingVm _going(Slot slot, Set<String> friends) {
    final bookings = db.bookings
        .where(
          (b) => b.slotId == slot.id && b.status == BookingStatus.confirmed,
        )
        .toList();
    final ids = <String>{for (final b in bookings) b.id};
    return GoingVm(
      total: slot.seatsBooked,
      solo: bookings.where((b) => b.guests == 1).length,
      friends: <String>{
        for (final g in db.bookingGuests.where(
          (g) => ids.contains(g.bookingId) && friends.contains(g.userId),
        ))
          if (db.profiles.get(g.userId!)?.friendsCanSeeTrips ?? false)
            backend.displayName(g.userId!),
      }.toList(),
    );
  }

  bool _placed(Experience e) {
    final c = db.cities.require(e.cityId);
    return MeetingSpot.isSet(
      e.meetingLat,
      e.meetingLng,
      cityLat: c.lat,
      cityLng: c.lng,
    );
  }

  /// The card with the session that fits [q], or null when [e] doesn't match.
  ExperienceCardVm? _match(
    Experience e,
    ExperienceQuery q,
    Set<String> wl,
    Set<String> friends, {
    Set<String> trending = const <String>{},
  }) {
    if (q.categoryIds.isNotEmpty && !q.categoryIds.contains(e.categoryId))
      return null;
    if (q.types.isNotEmpty && !q.types.any((type) => _matchesType(e, type)))
      return null;
    if (q.difficulties.isNotEmpty && !q.difficulties.contains(e.difficulty))
      return null;
    if (q.beginnerOnly && !e.beginnerFriendly) return null;
    if (q.soloOnly && !e.goodForSolo) return null;
    if (!e.tags.toSet().containsAll(q.tags)) return null;
    if (q.goodFor.isNotEmpty && !q.goodFor.every((tag) => _matchesGoodFor(e, tag)))
      return null;
    if (q.accessibility.isNotEmpty && !q.accessibility.every(e.tags.contains))
      return null;
    if (q.originalsOnly && !(db.hosts.get(e.hostId)?.isStarHost ?? false))
      return null;
    if (q.languages.isNotEmpty &&
        !ListingLanguages.of(e.tags).any(q.languages.contains))
      return null;
    if (q.guests > e.maxGroupSize) return null;
    if (q.minDurationMinutes != null && e.durationMinutes < q.minDurationMinutes!)
      return null;
    if (q.maxDurationMinutes != null && e.durationMinutes > q.maxDurationMinutes!)
      return null;
    for (final f in q.quick) {
      final fits = f.matches(
        categoryId: e.categoryId,
        tags: e.tags,
        maxGroupSize: e.maxGroupSize,
        minAge: e.minAge,
        isEasy: e.difficulty == DifficultyLevel.easy,
        beginnerFriendly: e.beginnerFriendly,
        isTrending: trending.contains(e.id),
      );
      if (!fits) return null;
    }
    // Where the mystery meets stays secret, so no place filter may find it.
    if (e.isMystery && (q.nearStation || q.neighbourhoodIds.isNotEmpty))
      return null;
    if (q.neighbourhoodIds.isNotEmpty &&
        !q.neighbourhoodIds.contains(e.neighbourhoodId))
      return null;
    if (q.nearStation &&
        (!_placed(e) ||
            !TravelTime.isNearStation(
              db.cities.require(e.cityId).slug,
              e.meetingLat,
              e.meetingLng,
            )))
      return null;
    final words = q.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isNotEmpty) {
      final hay =
          '${e.title} ${e.summary} ${e.tags.join(' ')} ${db.categories.get(e.categoryId)?.name ?? ''} ${e.neighbourhoodId == null || e.isMystery ? '' : db.neighbourhoods.get(e.neighbourhoodId!)?.name ?? ''} ${e.isMystery ? '' : db.hosts.get(e.hostId)?.displayName ?? ''}'
              .toLowerCase();
      if (!words.every(hay.contains)) return null;
    }
    final slot = _firstOpenIn(
      e.id,
      q.from ?? now,
      q.to ?? now.add(const Duration(days: 60)),
      dealOnly: q.dealsOnly,
      timeOfDay: q.timeOfDay,
      seats: q.guests,
    );
    if ((q.from != null ||
            q.to != null ||
            q.dealsOnly ||
            q.timeOfDay.isNotEmpty ||
            q.guests > 1) &&
        slot == null)
      return null;
    final card = _card(e, slot: slot, wishlist: wl, friends: friends);
    if (q.minPricePaise != null && card.pricePaise < q.minPricePaise!)
      return null;
    return q.maxPricePaise != null && card.pricePaise > q.maxPricePaise!
        ? null
        : card;
  }

  bool _matchesType(Experience e, String type) {
    final tags = e.tags.map((t) => t.toLowerCase()).toSet();
    final category = e.categoryId;
    bool hasAny(Iterable<String> values) => values.any(tags.contains);
    return switch (type) {
      'architecture' => hasAny(<String>{'architecture'}),
      'art_workshops' => category == 'workshops' || hasAny(<String>{'art', 'craft'}),
      'beauty' => hasAny(<String>{'beauty'}),
      'cooking' => category == 'food' || hasAny(<String>{'cooking'}),
      'cultural_tours' => category == 'walks' || hasAny(<String>{'heritage', 'culture'}),
      'dining' => category == 'food' || hasAny(<String>{'dining'}),
      'flying' => hasAny(<String>{'flying'}),
      'food_tours' => category == 'food' || hasAny(<String>{'food', 'street food'}),
      'galleries' => hasAny(<String>{'gallery', 'galleries', 'art'}),
      'landmarks' => hasAny(<String>{'fort', 'landmark', 'UNESCO'.toLowerCase()}),
      'museums' => hasAny(<String>{'museum', 'history'}),
      'outdoors' => category == 'treks' || category == 'camping' || hasAny(<String>{'nature', 'adventure'}),
      'performances' => category == 'nightlife' || hasAny(<String>{'music', 'performance'}),
      'shopping_fashion' => hasAny(<String>{'shopping', 'fashion'}),
      'tastings' => hasAny(<String>{'tasting', 'tastings'}),
      'water_sports' => category == 'water' || hasAny(<String>{'water', 'kayaking'}),
      'wellness' => category == 'wellness' || hasAny(<String>{'wellness'}),
      'wildlife' => hasAny(<String>{'wildlife', 'birds'}),
      'workouts' => category == 'dance_fitness' || hasAny(<String>{'fitness', 'workout'}),
      _ => false,
    };
  }

  bool _matchesGoodFor(Experience e, String tag) {
    final tags = e.tags.map((t) => t.toLowerCase()).toSet();
    return switch (tag) {
      'kids' => tags.contains('kid friendly') || (e.minAge ?? 18) < 13,
      'big_groups' => e.maxGroupSize >= 8,
      'going_solo' => e.goodForSolo,
      'couples' => tags.contains('date idea') || tags.contains('couples'),
      'first_timers' => e.beginnerFriendly || tags.contains('beginner'),
      'locals' => tags.contains('local') || tags.contains('local favourite'),
      _ => false,
    };
  }

  @override
  Future<AppResult<List<ExperienceCardVm>>> search(ExperienceQuery q) =>
      run(() {
        final wl = backend.wishlistIds();
        final friends = _friendIds();
        final trending = _trending(q, q.cityId);
        final out = <ExperienceCardVm>[
          for (final e in backend.visibleExperiences(cityId: q.cityId))
            ?_match(e, q, wl, friends, trending: trending),
        ];
        int soon(ExperienceCardVm c) =>
            c.nextSlot?.slot.startsAt.millisecondsSinceEpoch ?? 1 << 52;
        switch (q.sort) {
          case ExperienceSort.recommended:
            out.sort(
              (a, b) =>
                  (b.experience.ratingAvg * 100 + b.experience.ratingCount / 50)
                      .compareTo(
                        a.experience.ratingAvg * 100 +
                            a.experience.ratingCount / 50,
                      ),
            );
          case ExperienceSort.soonest:
            out.sort((a, b) => soon(a).compareTo(soon(b)));
          case ExperienceSort.priceLow:
            out.sort((a, b) => a.pricePaise.compareTo(b.pricePaise));
          case ExperienceSort.priceHigh:
            out.sort((a, b) => b.pricePaise.compareTo(a.pricePaise));
          case ExperienceSort.rating:
            out.sort(
              (a, b) =>
                  b.experience.ratingAvg.compareTo(a.experience.ratingAvg),
            );
        }
        return out;
      });

  @override
  Future<AppResult<List<ExperienceCardVm>>> deals(
    String cityId,
    DealWindow window,
  ) => run(() {
    final (from, to) = _dealWindow(window);
    return _deals(cityId, from, to);
  });

  ExperienceDetailVm _detail(String idOrSlug) {
    final e = backend.experienceByIdOrSlug(idOrSlug);
    if (e == null)
      throw const AppFailure.notFound(
        'This experience isn’t available any more.',
      );
    final visible = backend.visibleExperience(e);
    final host = backend.myHost;
    final isOwner = host != null && host.id == e.hostId;
    if (visible == null && !isOwner && !(backend.session?.isAdmin ?? false)) {
      throw const AppFailure.notFound(
        'This experience isn’t available any more.',
      );
    }
    return backend.detailVm(e);
  }

  @override
  Future<AppResult<ExperienceDetailVm>> detail(String idOrSlug) =>
      run(() => _detail(idOrSlug));

  @override
  Stream<ExperienceDetailVm?> watchDetail(String idOrSlug) => watch(
    <String>{
      Tables.experiences,
      Tables.slots,
      Tables.slotDiscounts,
      Tables.reviews,
      Tables.wishlists,
      Tables.reviewVotes,
    },
    () {
      try {
        return _detail(idOrSlug);
      } on AppFailure {
        return null;
      }
    },
  );

  @override
  Future<AppResult<List<ExperienceCardVm>>> cardsByIds(List<String> ids) =>
      run(() {
        final wl = backend.wishlistIds();
        return <ExperienceCardVm>[
          for (final id in ids)
            if (db.experiences.get(id) case final e?)
              if (backend.visibleExperience(e) case final v?)
                _card(v, wishlist: wl),
        ];
      });

  @override
  Future<AppResult<MysteryVm>> mystery(String cityId) => run(
    () => _mystery(
      backend
          .visibleExperiences(cityId: cityId)
          .firstWhere(
            (e) => e.isMystery,
            orElse: () => backend.visibleExperiences().firstWhere(
              (e) => e.isMystery,
              orElse: () => throw const AppFailure.notFound(
                'No mystery experience this week.',
              ),
            ),
          ),
    ),
  );

  MysteryVm _mystery(Experience e) {
    final me = backend.meIdOrNull;
    final booking = me == null
        ? null
        : db.bookings.firstWhere(
            (b) =>
                b.userId == me &&
                b.experienceId == e.id &&
                (b.status == BookingStatus.confirmed ||
                    b.status == BookingStatus.awaitingFriends) &&
                db.slots.require(b.slotId).startsAt.isAfter(now),
          );
    final slot = booking != null
        ? backend.slotVm(db.slots.require(booking.slotId))
        : backend.nextOpenSlot(e.id);
    final revealAt = (slot?.slot.startsAt ?? now.add(const Duration(days: 7)))
        .subtract(const Duration(hours: 24));
    return MysteryVm(
      card: _card(e, slot: slot),
      clues:
          mysteryClues[e.slug] ??
          const <String>[
            'Somewhere you’ve walked past a hundred times.',
            'Comfortable shoes recommended.',
            'Ends with a snack.',
          ],
      revealAt: revealAt,
      revealed: booking != null && !now.isBefore(revealAt),
      bookingCode: booking?.code,
    );
  }

  @override
  Future<AppResult<List<String>>> popularSearches(String cityId) => run(
    () =>
        popularSearchSeeds[db.cities.get(cityId)?.slug] ??
        popularSearchSeeds['mumbai']!,
    latency: false,
  );

  @override
  Future<AppResult<List<WeekendPlan>>> planWeekend(PlanRequest request) =>
      run(() async {
        final ist = now.ist;
        final today = fromIst(ist.year, ist.month, ist.day);
        final (from, to) = switch (request.when) {
          PlanWhen.today => (today, today.add(const Duration(days: 1))),
          PlanWhen.tonight => (now, today.add(const Duration(days: 1))),
          PlanWhen.tomorrow => (
            today.add(const Duration(days: 1)),
            today.add(const Duration(days: 2)),
          ),
          PlanWhen.thisWeekend => _weekend(),
          PlanWhen.nextWeekend => _weekend(next: true),
          PlanWhen.custom => (
            request.date == null
                ? today
                : fromIst(
                    request.date!.year,
                    request.date!.month,
                    request.date!.day,
                  ),
            request.date == null
                ? today.add(const Duration(days: 1))
                : fromIst(
                    request.date!.year,
                    request.date!.month,
                    request.date!.day,
                  ).add(const Duration(days: 1)),
          ),
        };
        final wl = backend.wishlistIds();
        final candidates = <PlanItem>[];
        for (final e in backend.visibleExperiences(cityId: request.cityId)) {
          if (e.isMystery) continue;
          for (final s in backend.upcomingSlots(e.id)) {
            if (s.isFull ||
                s.slot.startsAt.isBefore(from) ||
                !s.slot.startsAt.isBefore(to))
              continue;
            if (request.who == PlanWho.family && (e.minAge ?? 0) > 12) continue;
            candidates.add(
              PlanItem(
                card: _card(e, slot: s, wishlist: wl),
                slot: s,
                reason: '',
              ),
            );
            break;
          }
        }
        // "Thinking" pause, like a real model call.
        await Future<void>.delayed(const Duration(milliseconds: 900));
        final plans = ai.planWeekend(request, candidates);
        if (plans.isEmpty)
          throw const AppFailure.notFound(
            'Nothing is open in that window. Try another day.',
          );
        return plans;
      });
}

// -------------------------------------------------------------------- slots

class MockSlotRepository extends MockRepo implements SlotRepository {
  MockSlotRepository(super.backend, super.fns);

  @override
  Stream<List<SlotVm>> watchSlots(String experienceId) => watch(<String>{
    Tables.slots,
    Tables.slotDiscounts,
  }, () => backend.upcomingSlots(experienceId));
}

// ----------------------------------------------------------------- wishlist

class MockWishlistRepository extends MockRepo implements WishlistRepository {
  MockWishlistRepository(super.backend, super.fns);

  @override
  Stream<Set<String>> watchIds() =>
      watch(<String>{Tables.wishlists}, backend.wishlistIds);

  @override
  Stream<List<ExperienceCardVm>> watchCards() => watch(
    <String>{
      Tables.wishlists,
      Tables.experiences,
      Tables.slots,
      Tables.slotDiscounts,
    },
    () {
      final me = backend.meIdOrNull;
      if (me == null) return const <ExperienceCardVm>[];
      final rows = db.wishlists.where((w) => w.userId == me).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final ids = rows.map((w) => w.experienceId).toSet();
      return <ExperienceCardVm>[
        for (final w in rows)
          if (db.experiences.get(w.experienceId) case final e?)
            if (backend.visibleExperience(e) case final v?)
              backend.cardVm(v, wishlist: ids),
      ];
    },
  );

  @override
  Future<AppResult<bool>> toggle(String experienceId) => run(() {
    final key = '$me|$experienceId';
    if (db.wishlists.contains(key)) {
      db.wishlists.remove(key);
      return false;
    }
    db.wishlists.put(
      Wishlist(userId: me, experienceId: experienceId, createdAt: now),
    );
    return true;
  }, latency: false);

  @override
  Future<AppResult<bool>> add(String experienceId) => run(() {
    if (!db.wishlists.contains('$me|$experienceId'))
      db.wishlists.put(
        Wishlist(userId: me, experienceId: experienceId, createdAt: now),
      );
    return true;
  }, latency: false);
}
