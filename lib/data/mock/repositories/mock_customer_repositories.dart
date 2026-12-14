import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../core/validators.dart';
import '../../../domain/gamification/level_rules.dart';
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
      badgeCount: db.userBadges.where((b) => b.userId == id).length,
      tripsCompleted: db.bookingGuests.where((g) => g.userId == id && g.status == GuestStatus.checkedIn).length,
      cityName: p.homeCityId == null ? 'Mumbai' : (db.cities.get(p.homeCityId!)?.name ?? 'Mumbai'),
    );
  }

  @override
  Stream<MeVm?> watchMe() => watch(<String>{Tables.profiles, Tables.userBadges, Tables.bookingGuests, Tables.levels}, _me);

  @override
  Future<AppResult<Profile>> getProfile(String userId) => run(() => db.profiles.get(userId) ?? (throw const AppFailure.notFound()));

  @override
  Future<AppResult<bool>> isUsernameAvailable(String username) => run(() {
        final u = username.trim().toLowerCase();
        return db.profiles.firstWhere((p) => p.username.toLowerCase() == u && p.id != backend.meIdOrNull) == null;
      });

  @override
  Future<AppResult<Profile>> completeSetup({required String fullName, required String cityId, required List<String> interests}) => run(() async {
        final err = Validators.name(fullName);
        if (err != null) throw AppFailure.validation(err);
        final p = db.profiles.require(me);
        var username = p.username;
        if (username.startsWith('wanderer_')) {
          final base = fullName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '.').replaceAll(RegExp(r'^\.+|\.+$'), '');
          username = base.length < 3 ? username : base;
          var i = 2;
          while (db.profiles.firstWhere((x) => x.username == username && x.id != p.id) != null) {
            username = '$base${i++}';
          }
        }
        final next = p.copyWith(fullName: fullName.trim(), homeCityId: cityId, interests: interests, username: username, updatedAt: now);
        db.profiles.put(next);
        db.meta['selected_city:${p.id}'] = cityId;
        db.markMetaChanged();
        final s = backend.session;
        if (s != null) await backend.setSession(s.copyWith(needsProfileSetup: false));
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
  }) =>
      run(() {
        final p = db.profiles.require(me);
        if (fullName != null) {
          final e = Validators.name(fullName);
          if (e != null) throw AppFailure.validation(e);
        }
        if (username != null && username != p.username) {
          final e = Validators.username(username);
          if (e != null) throw AppFailure.validation(e);
          if (db.profiles.firstWhere((x) => x.username == username && x.id != p.id) != null) {
            throw const AppFailure.conflict('That username is taken.', code: 'username_taken');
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
  Future<AppResult<Profile>> changePhone({required String newPhone, required String otp}) => run(() async {
        final err = Validators.phone(newPhone);
        if (err != null) throw AppFailure.validation(err);
        if (otp.trim() != '123456') throw const AppFailure.validation('That code isn’t right.', code: 'otp_wrong');
        final e164 = Validators.toE164(newPhone);
        if (db.profiles.firstWhere((p) => p.phoneE164 == e164 && p.id != me) != null) {
          throw const AppFailure.conflict('That number is already linked to another account.');
        }
        final p = db.profiles.require(me).copyWith(phoneE164: e164, updatedAt: now);
        db.profiles.put(p);
        return p;
      });

  @override
  Stream<List<EmergencyContact>> watchEmergencyContacts() =>
      watch(<String>{Tables.emergencyContacts}, () => db.emergencyContacts.where((c) => c.userId == backend.meIdOrNull)..sort((a, b) => a.createdAt.compareTo(b.createdAt)));

  @override
  Future<AppResult<EmergencyContact>> addEmergencyContact({required String name, required String phone, String? relation, bool shareTripPlans = true}) => run(() {
        final ne = Validators.name(name);
        if (ne != null) throw AppFailure.validation(ne);
        final pe = Validators.phone(phone);
        if (pe != null) throw AppFailure.validation(pe);
        if (db.emergencyContacts.where((c) => c.userId == me).length >= 3) throw const AppFailure.validation('You can add up to 3 emergency contacts.');
        final c = EmergencyContact(
            id: Ids.uuid(), userId: me, name: name.trim(), phoneE164: Validators.toE164(phone), relation: relation, shareTripPlans: shareTripPlans, createdAt: now);
        db.emergencyContacts.put(c);
        return c;
      });

  @override
  Future<AppResult<void>> removeEmergencyContact(String id) => run(() => db.emergencyContacts.remove(id));

  @override
  Future<AppResult<void>> setShareTripPlans(String id, bool value) =>
      run(() => db.emergencyContacts.update(id, (c) => c.copyWith(shareTripPlans: value)), latency: false);

  @override
  Stream<NotificationPreference?> watchNotificationPreferences() => watch(<String>{Tables.notificationPreferences}, () {
        final id = backend.meIdOrNull;
        return id == null ? null : (db.notificationPreferences.get(id) ?? NotificationPreference(userId: id));
      });

  @override
  Future<AppResult<void>> updateNotificationPreferences(NotificationPreference prefs) =>
      run(() => db.notificationPreferences.put(prefs.copyWith(userId: me)), latency: false);
}

// --------------------------------------------------------------------- city

class MockCityRepository extends MockRepo implements CityRepository {
  MockCityRepository(super.backend, super.fns);

  @override
  Future<AppResult<List<City>>> cities() => run(() => db.cities.where((c) => c.isLive)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  @override
  Future<AppResult<List<Neighbourhood>>> neighbourhoods(String cityId) =>
      run(() => db.neighbourhoods.where((n) => n.cityId == cityId)..sort((a, b) => a.name.compareTo(b.name)));

  City _selected() {
    final id = backend.meIdOrNull;
    final chosen = id == null ? db.meta['selected_city'] : (db.meta['selected_city:$id'] ?? db.profiles.get(id)?.homeCityId);
    final city = chosen is String ? db.cities.get(chosen) : null;
    return city ?? (db.cities.where((c) => c.isLive)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))).first;
  }

  @override
  Stream<City?> watchSelectedCity() => watch(<String>{Tables.cities, 'city'}, _selected);

  @override
  Future<void> selectCity(String cityId) async {
    final id = backend.meIdOrNull;
    db.meta[id == null ? 'selected_city' : 'selected_city:$id'] = cityId;
    db.markMetaChanged();
    db.notify(<String>{'city'});
  }
}

// -------------------------------------------------------------- experiences

class MockExperienceRepository extends MockRepo implements ExperienceRepository {
  MockExperienceRepository(super.backend, super.fns, {this.ai = const MockAi()});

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
    for (final b in db.bookings.where((b) => b.experienceId == experienceId && (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends))) {
      if (!db.slots.require(b.slotId).startsAt.isAfter(now)) continue;
      for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.userId != null && friends.contains(g.userId))) {
        names.add(backend.displayName(g.userId!).split(' ').first);
      }
    }
    return names.toList();
  }

  ExperienceCardVm _card(Experience e, {SlotVm? slot, Set<String>? wishlist, Set<String>? friends}) {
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
      questName: vm.questName,
      isWishlisted: vm.isWishlisted,
      friendsGoing: going,
    );
  }

  List<ExperienceCategory> _categories() => db.categories.all..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<AppResult<List<ExperienceCategory>>> categories() => run(_categories);

  /// IST start of the current (or next) weekend and its end.
  (DateTime, DateTime) _weekend({bool next = false}) {
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    final wd = ist.weekday; // Mon 1 … Sun 7
    final daysToSat = wd >= DateTime.saturday ? (wd == DateTime.saturday ? 0 : -1) : DateTime.saturday - wd;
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
      DealWindow.tomorrow => (today.add(const Duration(days: 1)), today.add(const Duration(days: 2))),
      DealWindow.weekend => _weekend(),
    };
  }

  SlotVm? _firstOpenIn(String experienceId, DateTime from, DateTime to, {bool dealOnly = false}) {
    for (final s in backend.upcomingSlots(experienceId)) {
      if (s.slot.startsAt.isBefore(from) || !s.slot.startsAt.isBefore(to) || s.isFull) continue;
      if (dealOnly && !s.hasDeal) continue;
      return s;
    }
    return null;
  }

  List<ExperienceCardVm> _deals(String cityId, DateTime from, DateTime to) {
    final wl = backend.wishlistIds();
    final friends = _friendIds();
    final out = <ExperienceCardVm>[];
    for (final e in backend.visibleExperiences(cityId: cityId)) {
      final s = _firstOpenIn(e.id, from, to, dealOnly: true);
      if (s != null) out.add(_card(e, slot: s, wishlist: wl, friends: friends));
    }
    out.sort((a, b) => a.nextSlot!.slot.startsAt.compareTo(b.nextSlot!.slot.startsAt));
    return out;
  }

  @override
  Future<AppResult<HomeFeed>> homeFeed(String cityId) => run(() {
        final city = db.cities.require(cityId);
        final wl = backend.wishlistIds();
        final friends = _friendIds();
        final visible = backend.visibleExperiences(cityId: cityId);
        final (wkFrom, wkTo) = _weekend();
        final weekend = <ExperienceCardVm>[
          for (final e in visible)
            if (_firstOpenIn(e.id, wkFrom, wkTo) case final s?) _card(e, slot: s, wishlist: wl, friends: friends),
        ]..sort((a, b) => b.experience.ratingAvg.compareTo(a.experience.ratingAvg));
        final deals = _deals(cityId, now, now.add(const Duration(hours: 72)));
        final group = <ExperienceCardVm>[
          for (final e in visible)
            if (e.tags.contains('group event') && backend.nextOpenSlot(e.id) != null) _card(e, wishlist: wl, friends: friends),
        ];
        final me = backend.meIdOrNull;
        final interests = me == null ? const <String>[] : (db.profiles.get(me)?.interests ?? const <String>[]);
        final done = me == null ? const <String>{} : db.bookings.where((b) => b.userId == me).map((b) => b.experienceId).toSet();
        double score(Experience e) => e.ratingAvg + (interests.contains(e.categoryId) ? 1 : 0) - (done.contains(e.id) ? 2 : 0) + (e.ratingCount / 1000);
        final recommended = (visible.where((e) => backend.nextOpenSlot(e.id) != null).toList()..sort((a, b) => score(b).compareTo(score(a))))
            .take(10)
            .map((e) => _card(e, wishlist: wl, friends: friends))
            .toList();
        QuestProgressVm? quest;
        final quests = db.quests.where((q) => q.cityId == cityId && q.isActive && q.endsAt.isAfter(now) && !q.startsAt.isAfter(now));
        final vms = quests.map((q) => backend.questVm(q, me)).toList()
          ..sort((a, b) {
            final ac = a.isComplete ? 1 : 0;
            final bc = b.isComplete ? 1 : 0;
            if (ac != bc) return ac.compareTo(bc);
            return b.fraction.compareTo(a.fraction);
          });
        if (vms.isNotEmpty && !vms.first.isComplete) quest = vms.first;
        return HomeFeed(
          city: city,
          categories: _categories(),
          thisWeekend: weekend.take(10).toList(),
          deals: deals,
          groupEvents: group,
          recommended: recommended,
          activeQuest: quest,
        );
      });

  @override
  Future<AppResult<List<ExperienceCardVm>>> search(ExperienceQuery q) => run(() {
        final wl = backend.wishlistIds();
        final friends = _friendIds();
        final text = q.text.trim().toLowerCase();
        final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
        final out = <ExperienceCardVm>[];
        for (final e in backend.visibleExperiences(cityId: q.cityId)) {
          if (q.categoryIds.isNotEmpty && !q.categoryIds.contains(e.categoryId)) continue;
          if (q.difficulties.isNotEmpty && !q.difficulties.contains(e.difficulty)) continue;
          if (q.beginnerOnly && !e.beginnerFriendly) continue;
          if (q.soloOnly && !e.goodForSolo) continue;
          if (words.isNotEmpty) {
            final hay = '${e.title} ${e.summary} ${e.tags.join(' ')} ${db.categories.get(e.categoryId)?.name ?? ''} ${e.neighbourhoodId == null ? '' : db.neighbourhoods.get(e.neighbourhoodId!)?.name ?? ''} ${db.hosts.get(e.hostId)?.displayName ?? ''}'
                .toLowerCase();
            if (!words.every(hay.contains)) continue;
          }
          final from = q.from ?? now;
          final to = q.to ?? now.add(const Duration(days: 60));
          final slot = _firstOpenIn(e.id, from, to, dealOnly: q.dealsOnly);
          if ((q.from != null || q.to != null || q.dealsOnly) && slot == null) continue;
          final card = _card(e, slot: slot, wishlist: wl, friends: friends);
          if (q.maxPricePaise != null && card.pricePaise > q.maxPricePaise!) continue;
          out.add(card);
        }
        int soon(ExperienceCardVm c) => c.nextSlot?.slot.startsAt.millisecondsSinceEpoch ?? 1 << 52;
        switch (q.sort) {
          case ExperienceSort.recommended:
            out.sort((a, b) => (b.experience.ratingAvg * 100 + b.experience.ratingCount / 50).compareTo(a.experience.ratingAvg * 100 + a.experience.ratingCount / 50));
          case ExperienceSort.soonest:
            out.sort((a, b) => soon(a).compareTo(soon(b)));
          case ExperienceSort.priceLow:
            out.sort((a, b) => a.pricePaise.compareTo(b.pricePaise));
          case ExperienceSort.priceHigh:
            out.sort((a, b) => b.pricePaise.compareTo(a.pricePaise));
          case ExperienceSort.rating:
            out.sort((a, b) => b.experience.ratingAvg.compareTo(a.experience.ratingAvg));
        }
        return out;
      });

  @override
  Future<AppResult<List<ExperienceCardVm>>> deals(String cityId, DealWindow window) => run(() {
        final (from, to) = _dealWindow(window);
        return _deals(cityId, from, to);
      });

  ExperienceDetailVm _detail(String idOrSlug) {
    final e = backend.experienceByIdOrSlug(idOrSlug);
    if (e == null) throw const AppFailure.notFound('This experience isn’t available any more.');
    final visible = backend.visibleExperience(e);
    final host = backend.myHost;
    final isOwner = host != null && host.id == e.hostId;
    if (visible == null && !isOwner && !(backend.session?.isAdmin ?? false)) {
      throw const AppFailure.notFound('This experience isn’t available any more.');
    }
    return backend.detailVm(e);
  }

  @override
  Future<AppResult<ExperienceDetailVm>> detail(String idOrSlug) => run(() => _detail(idOrSlug));

  @override
  Stream<ExperienceDetailVm?> watchDetail(String idOrSlug) => watch(
        <String>{Tables.experiences, Tables.slots, Tables.slotDiscounts, Tables.reviews, Tables.wishlists, Tables.waitlist, Tables.reviewVotes},
        () {
          try {
            return _detail(idOrSlug);
          } on AppFailure {
            return null;
          }
        },
      );

  @override
  Future<AppResult<List<ExperienceCardVm>>> cardsByIds(List<String> ids) => run(() {
        final wl = backend.wishlistIds();
        return <ExperienceCardVm>[
          for (final id in ids)
            if (db.experiences.get(id) case final e?)
              if (backend.visibleExperience(e) case final v?) _card(v, wishlist: wl),
        ];
      });

  @override
  Future<AppResult<MysteryVm>> mystery(String cityId) => run(() {
        final e = backend.visibleExperiences(cityId: cityId).firstWhere((e) => e.isMystery,
            orElse: () => backend.visibleExperiences().firstWhere((e) => e.isMystery, orElse: () => throw const AppFailure.notFound('No mystery experience this week.')));
        final me = backend.meIdOrNull;
        final booking = me == null
            ? null
            : db.bookings.firstWhere((b) =>
                b.userId == me &&
                b.experienceId == e.id &&
                (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends) &&
                db.slots.require(b.slotId).startsAt.isAfter(now));
        final slot = booking != null ? backend.slotVm(db.slots.require(booking.slotId)) : backend.nextOpenSlot(e.id);
        final revealAt = (slot?.slot.startsAt ?? now.add(const Duration(days: 7))).subtract(const Duration(hours: 24));
        return MysteryVm(
          card: _card(e, slot: slot),
          clues: mysteryClues[e.slug] ?? const <String>['Somewhere you’ve walked past a hundred times.', 'Comfortable shoes recommended.', 'Ends with a snack.'],
          revealAt: revealAt,
          revealed: booking != null && !now.isBefore(revealAt),
          bookingCode: booking?.code,
        );
      });

  @override
  Future<AppResult<List<String>>> popularSearches(String cityId) =>
      run(() => popularSearchSeeds[db.cities.get(cityId)?.slug] ?? popularSearchSeeds['mumbai']!, latency: false);

  @override
  Future<AppResult<List<WeekendPlan>>> planWeekend(PlanRequest request) => run(() async {
        final ist = now.ist;
        final today = fromIst(ist.year, ist.month, ist.day);
        final (from, to) = switch (request.when) {
          PlanWhen.tonight => (now, today.add(const Duration(days: 1))),
          PlanWhen.tomorrow => (today.add(const Duration(days: 1)), today.add(const Duration(days: 2))),
          PlanWhen.thisWeekend => _weekend(),
          PlanWhen.nextWeekend => _weekend(next: true),
        };
        final wl = backend.wishlistIds();
        final candidates = <PlanItem>[];
        for (final e in backend.visibleExperiences(cityId: request.cityId)) {
          if (e.isMystery) continue;
          for (final s in backend.upcomingSlots(e.id)) {
            if (s.isFull || s.slot.startsAt.isBefore(from) || !s.slot.startsAt.isBefore(to)) continue;
            if (request.who == PlanWho.family && (e.minAge ?? 0) > 12) continue;
            candidates.add(PlanItem(card: _card(e, slot: s, wishlist: wl), slot: s, reason: ''));
            break;
          }
        }
        // "Thinking" pause, like a real model call.
        await Future<void>.delayed(const Duration(milliseconds: 900));
        final plans = ai.planWeekend(request, candidates);
        if (plans.isEmpty) throw const AppFailure.notFound('Nothing is open in that window. Try another day.');
        return plans;
      });
}

// -------------------------------------------------------------------- slots

class MockSlotRepository extends MockRepo implements SlotRepository {
  MockSlotRepository(super.backend, super.fns);

  @override
  Stream<List<SlotVm>> watchSlots(String experienceId) =>
      watch(<String>{Tables.slots, Tables.slotDiscounts}, () => backend.upcomingSlots(experienceId));

  @override
  Future<AppResult<void>> joinWaitlist(String slotId, int seats) => run(() {
        if (seats < 1) throw const AppFailure.validation('Choose at least 1 seat.');
        final existing = db.waitlist.firstWhere((w) => w.slotId == slotId && w.userId == me);
        if (existing != null) {
          db.waitlist.put(existing.copyWith(seats: seats));
          return;
        }
        db.waitlist.put(Waitlist(id: Ids.uuid(), slotId: slotId, userId: me, seats: seats, createdAt: now));
      });

  @override
  Future<AppResult<void>> leaveWaitlist(String slotId) => run(() => db.waitlist.removeWhere((w) => w.slotId == slotId && w.userId == me));
}

// ----------------------------------------------------------------- wishlist

class MockWishlistRepository extends MockRepo implements WishlistRepository {
  MockWishlistRepository(super.backend, super.fns);

  @override
  Stream<Set<String>> watchIds() => watch(<String>{Tables.wishlists}, backend.wishlistIds);

  @override
  Stream<List<ExperienceCardVm>> watchCards() => watch(<String>{Tables.wishlists, Tables.experiences, Tables.slots, Tables.slotDiscounts}, () {
        final me = backend.meIdOrNull;
        if (me == null) return const <ExperienceCardVm>[];
        final rows = db.wishlists.where((w) => w.userId == me).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final ids = rows.map((w) => w.experienceId).toSet();
        return <ExperienceCardVm>[
          for (final w in rows)
            if (db.experiences.get(w.experienceId) case final e?)
              if (backend.visibleExperience(e) case final v?) backend.cardVm(v, wishlist: ids),
        ];
      });

  @override
  Future<AppResult<bool>> toggle(String experienceId) => run(() {
        final key = '$me|$experienceId';
        if (db.wishlists.contains(key)) {
          db.wishlists.remove(key);
          return false;
        }
        db.wishlists.put(Wishlist(userId: me, experienceId: experienceId, createdAt: now));
        return true;
      }, latency: false);
}
