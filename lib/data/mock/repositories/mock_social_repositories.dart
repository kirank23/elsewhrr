import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../domain/gamification/badge_rules.dart';
import '../../../domain/gamification/level_rules.dart';
import '../../../domain/gamification/streak_rules.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/contacts_repository.dart';
import '../../repositories/experience_repository.dart';
import '../../repositories/gamification_repository.dart';
import '../../repositories/messaging_repository.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/review_repository.dart';
import '../../repositories/social_repository.dart';
import '../functions/badge_facts.dart';
import '../mock_database.dart';
import 'mock_repo.dart';

// ------------------------------------------------------------------ reviews

class MockReviewRepository extends MockRepo implements ReviewRepository {
  MockReviewRepository(super.backend, super.fns);

  static const Duration editWindow = Duration(days: 30);
  static const Duration writeWindow = Duration(days: 30);

  @override
  Future<AppResult<ExperienceReviewsVm>> forExperience(String experienceId, {ReviewFilter filter = ReviewFilter.all}) => run(() {
    final e = backend.experienceByIdOrSlug(experienceId);
    if (e == null) throw const AppFailure.notFound();
    final all = db.reviews.where((r) => r.experienceId == e.id)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final tags = <String, int>{};
    for (final r in all) {
      for (final t in r.tags) {
        tags[t] = (tags[t] ?? 0) + 1;
      }
    }
    final sortedTags = Map<String, int>.fromEntries(tags.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
    final filtered = all.where(
      (r) => switch (filter) {
        ReviewFilter.all => true,
        ReviewFilter.withPhotos => r.photoUrls.isNotEmpty,
        ReviewFilter.fiveStar => r.rating == 5,
        ReviewFilter.critical => r.rating <= 3,
        ReviewFilter.hostReplied => r.hostReply != null,
      },
    );
    return ExperienceReviewsVm(
      experience: e,
      average: e.ratingAvg,
      totalCount: e.ratingCount,
      distribution: backend.ratingDistribution(e.id),
      tagCounts: sortedTags,
      reviews: filtered.map(backend.reviewVm).toList(),
    );
  });

  bool _attended(Booking b, String userId) =>
      db.bookingGuests.where((g) => g.bookingId == b.id && g.userId == userId && g.status == GuestStatus.checkedIn).isNotEmpty;

  @override
  Stream<List<ReviewToWriteVm>> watchToWrite() => watch(<String>{Tables.reviews, Tables.bookings, Tables.bookingGuests}, () {
    final id = backend.meIdOrNull;
    if (id == null) return const <ReviewToWriteVm>[];
    final out = <ReviewToWriteVm>[];
    for (final b in db.bookings.where((b) => b.userId == id && b.status == BookingStatus.completed)) {
      if (db.reviews.firstWhere((r) => r.bookingId == b.id) != null) continue;
      final slot = db.slots.require(b.slotId);
      if (slot.endsAt.isAfter(now) || now.difference(slot.endsAt) > writeWindow) continue;
      if (!_attended(b, id)) continue;
      final e = db.experiences.require(b.experienceId);
      out.add(ReviewToWriteVm(booking: b, experience: e, endedAt: slot.endsAt, coverImage: backend.coverImage(e.id)));
    }
    out.sort((a, b) => b.endedAt.compareTo(a.endedAt));
    return out;
  });

  @override
  Stream<List<MyReviewVm>> watchWritten() => watch(<String>{Tables.reviews}, () {
    final id = backend.meIdOrNull;
    return (db.reviews.where((r) => r.userId == id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        .map(
          (r) => MyReviewVm(
            review: r,
            experience: db.experiences.require(r.experienceId),
            editableUntil: r.createdAt.add(editWindow),
            coverImage: backend.coverImage(r.experienceId),
          ),
        )
        .toList();
  });

  void _rerateHost(String hostId) {
    final h = db.hosts.require(hostId);
    final exps = db.experiences.where((e) => e.hostId == hostId && e.ratingCount > 0);
    final count = exps.fold<int>(0, (a, e) => a + e.ratingCount);
    if (count == 0) return;
    final avg = exps.fold<double>(0, (a, e) => a + e.ratingAvg * e.ratingCount) / count;
    db.hosts.put(h.copyWith(ratingAvg: double.parse(avg.toStringAsFixed(2)), ratingCount: count));
  }

  @override
  Future<AppResult<int>> submit({
    required String bookingId,
    required int rating,
    required List<String> tags,
    String? body,
    List<String> photoUrls = const <String>[],
    bool showName = true,
  }) => tx(() {
    if (rating < 1 || rating > 5) throw const AppFailure.validation('Pick 1 to 5 stars.');
    final b = db.bookings.get(bookingId);
    if (b == null || b.userId != me) throw const AppFailure.notFound();
    if (b.status != BookingStatus.completed || !_attended(b, me)) throw const AppFailure.validation('You can review once you’ve checked in.');
    if (db.reviews.firstWhere((r) => r.bookingId == b.id) != null) throw const AppFailure.conflict('You’ve already reviewed this booking.');
    if ((body ?? '').length > 2000) throw const AppFailure.validation('Keep it under 2,000 characters.');
    final e = db.experiences.require(b.experienceId);
    // Keep lifetime count in step: the new review adds one.
    db.experiences.put(
      e.copyWith(ratingAvg: double.parse(((e.ratingAvg * e.ratingCount + rating) / (e.ratingCount + 1)).toStringAsFixed(2)), ratingCount: e.ratingCount + 1),
    );
    db.reviews.put(
      Review(
        id: Ids.uuid(),
        bookingId: b.id,
        experienceId: e.id,
        userId: me,
        rating: rating,
        tags: tags,
        body: body?.trim().isEmpty ?? true ? null : body!.trim(),
        photoUrls: photoUrls,
        showName: showName,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _rerateHost(e.hostId);
    final already = db.xpEvents.where((x) => x.userId == me && x.source == XpSource.review && x.refId == b.id).isNotEmpty;
    final xp = fns.awardXp(me, XpSource.review, XpRules.reviewXp(alreadyAwardedForBooking: already), refId: b.id);
    fns.awardXp.notify(
      db.hosts.require(e.hostId).userId,
      NotificationType.host,
      'New $rating★ review',
      '${backend.displayName(me).split(' ').first} reviewed ${e.title}.',
      '/host',
    );
    return xp;
  });

  @override
  Future<AppResult<void>> edit(String reviewId, {required int rating, required List<String> tags, String? body, bool showName = true}) => tx(() {
    final r = db.reviews.require(reviewId);
    if (r.userId != me) throw const AppFailure.unauthorized();
    if (now.isAfter(r.createdAt.add(editWindow))) throw const AppFailure.validation('Reviews can be edited for 30 days.');
    if (rating < 1 || rating > 5) throw const AppFailure.validation('Pick 1 to 5 stars.');
    final e = db.experiences.require(r.experienceId);
    if (e.ratingCount > 0 && rating != r.rating) {
      db.experiences.put(e.copyWith(ratingAvg: double.parse(((e.ratingAvg * e.ratingCount - r.rating + rating) / e.ratingCount).toStringAsFixed(2))));
    }
    db.reviews.put(r.copyWith(rating: rating, tags: tags, body: body?.trim().isEmpty ?? true ? null : body!.trim(), showName: showName, updatedAt: now));
    _rerateHost(e.hostId);
  });

  @override
  Future<AppResult<void>> toggleHelpful(String reviewId) => tx(() {
    final r = db.reviews.require(reviewId);
    if (r.userId == me) throw const AppFailure.validation('You can’t vote on your own review.');
    final key = '$reviewId|$me';
    if (db.reviewVotes.contains(key)) {
      db.reviewVotes.remove(key);
      db.reviews.put(r.copyWith(helpfulCount: (r.helpfulCount - 1).clamp(0, 1 << 30)));
    } else {
      db.reviewVotes.put(ReviewVote(reviewId: reviewId, userId: me));
      db.reviews.put(r.copyWith(helpfulCount: r.helpfulCount + 1));
    }
  });

  @override
  Future<AppResult<void>> report(String reviewId, String reason) => run(
    () => db.reports.put(
      Report(id: Ids.uuid(), reporterId: me, targetType: ReportTarget.review, targetId: reviewId, reason: reason, status: 'open', createdAt: now),
    ),
  );

  @override
  Future<AppResult<void>> reply(String reviewId, String reply) => run(() {
    final r = db.reviews.require(reviewId);
    final host = backend.myHost;
    if (host == null || db.experiences.require(r.experienceId).hostId != host.id) throw const AppFailure.unauthorized('Only the host can reply.');
    if (reply.trim().isEmpty) throw const AppFailure.validation('Write a reply first.');
    db.reviews.put(r.copyWith(hostReply: reply.trim(), hostRepliedAt: now));
    fns.awardXp.notify(r.userId, NotificationType.trip, '${host.displayName} replied to your review', reply.trim(), '/account/reviews');
  });
}

// -------------------------------------------------------------- gamification

class MockGamificationRepository extends MockRepo implements GamificationRepository {
  MockGamificationRepository(super.backend, super.fns);

  List<Level> get _levels => db.levels.all..sort((a, b) => a.minXp.compareTo(b.minXp));

  List<BadgeVm> _badges(String userId) {
    final earned = <String, UserBadge>{for (final b in db.userBadges.where((b) => b.userId == userId)) b.badgeId: b};
    final facts = badgeFacts(db, userId);
    final questByBadge = <String, Quest>{for (final q in db.quests.all) q.badgeId: q};
    final out = <BadgeVm>[];
    for (final b in db.badges.all) {
      final mine = earned[b.id];
      if (b.isHidden && mine == null) continue;
      if (mine == null && b.availableTo != null && b.availableTo!.isBefore(now)) continue;
      double progress = 0;
      if (mine == null) {
        final q = questByBadge[b.id];
        progress = q != null ? backend.questVm(q, userId).fraction : BadgeRules.progress(b.slug, facts);
      }
      out.add(
        BadgeVm(
          badge: b,
          earnedAt: mine?.earnedAt,
          progress: mine != null ? 1 : progress,
          cityName: b.cityId == null ? null : db.cities.get(b.cityId!)?.name,
          seenCelebration: mine?.seenCelebration ?? true,
        ),
      );
    }
    out.sort((a, b) {
      if (a.earned != b.earned) return a.earned ? -1 : 1;
      if (a.earned) return b.earnedAt!.compareTo(a.earnedAt!);
      return b.progress.compareTo(a.progress);
    });
    return out;
  }

  StreakState _streakState(Streak? s) =>
      StreakState(currentMonths: s?.currentMonths ?? 0, bestMonths: s?.bestMonths ?? 0, lastMonth: s?.lastMonth, freezesLeft: s?.freezesLeft ?? 1);

  @override
  Stream<PassportVm?> watchPassport() => watch(
    <String>{Tables.profiles, Tables.userBadges, Tables.userQuestProgress, Tables.streaks, Tables.userNeighbourhoods, Tables.quests, Tables.bookingGuests},
    () {
      final id = backend.meIdOrNull;
      if (id == null) return null;
      final p = db.profiles.get(id);
      if (p == null) return null;
      final cityId = p.homeCityId;
      final quests =
          db.quests
              .where(
                (q) =>
                    q.isActive &&
                    (q.cityId == cityId || db.userQuestProgress.contains('$id|${q.id}')) &&
                    (q.endsAt.isAfter(now) || db.userQuestProgress.contains('$id|${q.id}')),
              )
              .map((q) => backend.questVm(q, id))
              .toList()
            ..sort((a, b) {
              if (a.isComplete != b.isComplete) return a.isComplete ? 1 : -1;
              return b.fraction.compareTo(a.fraction);
            });
      final hoods = cityId == null ? const <Neighbourhood>[] : db.neighbourhoods.where((n) => n.cityId == cityId);
      final explored = db.userNeighbourhoods.where((u) => u.userId == id).map((u) => u.neighbourhoodId).toSet();
      return PassportVm(
        profile: p,
        level: LevelRules.progress(p.xp, _levels),
        quests: quests,
        badges: _badges(id),
        streakMonths: StreakRules.displayMonths(_streakState(db.streaks.get(id)), now),
        referralCode: p.referralCode,
        referralRewardPaise: backend.configInt('referral_reward_paise', 20000),
        neighbourhoodsExplored: hoods.where((n) => explored.contains(n.id)).length,
        neighbourhoodsTotal: hoods.length,
      );
    },
  );

  @override
  Future<AppResult<QuestProgressVm>> quest(String questId) => run(() {
    final q = db.quests.get(questId);
    if (q == null) throw const AppFailure.notFound('That quest has ended.');
    return backend.questVm(q, backend.meIdOrNull);
  });

  @override
  Stream<LevelsVm?> watchLevels() => watch(<String>{Tables.profiles, Tables.xpEvents, Tables.streaks}, () {
    final id = backend.meIdOrNull;
    final p = id == null ? null : db.profiles.get(id);
    if (p == null) return null;
    final perks = <int, List<LevelPerk>>{};
    for (final perk in db.levelPerks.all) {
      perks.putIfAbsent(perk.levelId, () => <LevelPerk>[]).add(perk);
    }
    final streak = db.streaks.get(p.id);
    return LevelsVm(
      progress: LevelRules.progress(p.xp, _levels),
      levels: _levels,
      perks: perks,
      streak: streak,
      displayStreak: StreakRules.displayMonths(_streakState(streak), now),
      recentXp: (db.xpEvents.where((x) => x.userId == p.id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(20).toList(),
    );
  });

  @override
  Future<AppResult<NeighbourhoodMapVm>> neighbourhoodMap(String cityId) => run(() {
    final city = db.cities.require(cityId);
    final hoods = db.neighbourhoods.where((n) => n.cityId == cityId)..sort((a, b) => a.name.compareTo(b.name));
    final id = backend.meIdOrNull;
    final explored = <String, DateTime>{
      for (final u in db.userNeighbourhoods.where((u) => u.userId == id))
        if (hoods.any((n) => n.id == u.neighbourhoodId)) u.neighbourhoodId: u.firstVisitedAt,
    };
    String? suggestedId;
    ExperienceCardVm? suggestion;
    final candidates = backend.visibleExperiences(cityId: cityId).where((e) => e.neighbourhoodId != null && !explored.containsKey(e.neighbourhoodId)).toList()
      ..sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
    for (final e in candidates) {
      final s = backend.nextOpenSlot(e.id);
      if (s == null) continue;
      suggestedId = e.neighbourhoodId;
      suggestion = backend.cardVm(e, slot: s);
      break;
    }
    return NeighbourhoodMapVm(city: city, neighbourhoods: hoods, explored: explored, suggestedId: suggestedId, suggestion: suggestion);
  });

  int _triviaXpToday(String userId) {
    final ist = now.ist;
    final start = fromIst(ist.year, ist.month, ist.day);
    return db.xpEvents.where((x) => x.userId == userId && x.source == XpSource.trivia && !x.createdAt.isBefore(start)).fold<int>(0, (a, x) => a + x.amount);
  }

  @override
  Future<AppResult<TriviaVm>> trivia(String bookingCode) => run(() {
    final b = backend.bookingByIdOrCode(bookingCode);
    if (b == null) throw const AppFailure.notFound();
    final e = db.experiences.require(b.experienceId);
    final qs = db.triviaQuestions.where((q) => q.experienceId == e.id);
    if (qs.isEmpty) throw const AppFailure.notFound('No trivia for this experience yet.');
    final ids = qs.map((q) => q.id).toSet();
    return TriviaVm(
      experience: e,
      questions: qs,
      attempts: <String, TriviaAttempt>{for (final a in db.triviaAttempts.where((a) => a.userId == me && ids.contains(a.questionId))) a.questionId: a},
      xpLeftToday: (XpRules.triviaDailyCap - _triviaXpToday(me)).clamp(0, XpRules.triviaDailyCap),
    );
  });

  @override
  Future<AppResult<TriviaAnswer>> answerTrivia(String questionId, int chosenIndex) => tx(() => fns.submitTrivia(me, questionId, chosenIndex));

  GuessGame _currentGame() {
    final p = db.profiles.get(me);
    final games = db.guessGames.where((g) => !g.weekStart.isAfter(now)).toList()..sort((a, b) => b.weekStart.compareTo(a.weekStart));
    if (games.isEmpty) throw const AppFailure.notFound('No game this week. Check back Monday.');
    return games.firstWhere((g) => g.cityId == p?.homeCityId, orElse: () => games.first);
  }

  @override
  Future<AppResult<GuessVm>> guessGame() => run(() {
    final g = _currentGame();
    final attempts = db.guessAttempts.where((a) => a.gameId == g.id && a.userId == me)..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final clues = attempts.fold<int>(1, (a, x) => x.cluesUsed > a ? x.cluesUsed : a);
    return GuessVm(
      game: g,
      cityName: db.cities.get(g.cityId)?.name ?? '',
      attempts: attempts,
      solved: attempts.any((a) => a.isCorrect),
      cluesRevealed: clues.clamp(1, g.clues.length),
    );
  });

  @override
  Future<AppResult<GuessResult>> submitGuess(String gameId, String guess, int cluesUsed) => tx(() {
    if (guess.trim().isEmpty) throw const AppFailure.validation('Type a guess first.');
    return fns.submitGuess(me, gameId, guess, cluesUsed);
  });

  @override
  Stream<List<StoryCardVm>> watchStoryCards() => watch(<String>{Tables.userStoryCards, Tables.storyCards}, () {
    final id = backend.meIdOrNull;
    final unlocked = <String, DateTime>{for (final u in db.userStoryCards.where((u) => u.userId == id)) u.storyCardId: u.unlockedAt};
    final out = <StoryCardVm>[
      for (final c in db.storyCards.all)
        StoryCardVm(
          card: c,
          experienceTitle: db.experiences.get(c.experienceId)?.title ?? '',
          unlockedAt: unlocked[c.id],
          phrase: db.phrases.firstWhere((p) => p.experienceId == c.experienceId),
        ),
    ];
    out.sort((a, b) {
      if (a.unlocked != b.unlocked) return a.unlocked ? -1 : 1;
      if (a.unlocked) return b.unlockedAt!.compareTo(a.unlockedAt!);
      return a.experienceTitle.compareTo(b.experienceTitle);
    });
    return out;
  });

  /// XP earned this calendar month (IST), for monthly leaderboards.
  int _monthXp(String userId) {
    final ist = now.ist;
    final start = fromIst(ist.year, ist.month, 1);
    return db.xpEvents.where((x) => x.userId == userId && !x.createdAt.isBefore(start)).fold<int>(0, (a, x) => a + x.amount);
  }

  List<LeaderboardEntry> _board(Iterable<Profile> people, String meId) {
    final rows = people.where((p) => !p.isDeleted && (p.showOnLeaderboards || p.id == meId)).map((p) => (p, _monthXp(p.id))).toList()
      ..sort((a, b) {
        final c = b.$2.compareTo(a.$2);
        return c != 0 ? c : a.$1.fullName.compareTo(b.$1.fullName);
      });
    return <LeaderboardEntry>[
      for (int i = 0; i < rows.length; i++) LeaderboardEntry(profile: rows[i].$1, xp: rows[i].$2, rank: i + 1, isMe: rows[i].$1.id == meId),
    ];
  }

  @override
  Future<AppResult<SquadVm>> squad() => run(() {
    final membership = db.squadMembers.where((m) => m.userId == me);
    if (membership.isEmpty) throw const AppFailure.notFound('You’re not in a squad yet. Add friends to start one.');
    final squad = db.squads.require(membership.first.squadId);
    final members = db.squadMembers.where((m) => m.squadId == squad.id).map((m) => db.profiles.require(m.userId)).toList();
    final friends = <String>{
      me,
      for (final f in db.friendships.all)
        if (f.userA == me) f.userB else if (f.userB == me) f.userA,
    };
    final p = db.profiles.require(me);
    final local = db.profiles.where((x) => x.homeCityId == p.homeCityId && x.fullName.isNotEmpty);
    final facts = badgeFacts(db, me);
    return SquadVm(
      squad: squad,
      members: members,
      questDone: BadgeRules.squadProgress(facts).clamp(0, BadgeRules.squadQuestTarget),
      questTarget: BadgeRules.squadQuestTarget,
      friendsBoard: _board(friends.map(db.profiles.get).whereType<Profile>(), me),
      neighbourhoodBoard: _board(local, me).take(20).toList(),
    );
  });

  @override
  Stream<List<CelebrationVm>> watchPendingCelebrations() => watch(<String>{Tables.userBadges}, () {
    final id = backend.meIdOrNull;
    if (id == null) return const <CelebrationVm>[];
    final p = db.profiles.get(id);
    final pending = db.userBadges.where((b) => b.userId == id && !b.seenCelebration).toList()..sort((a, b) => a.earnedAt.compareTo(b.earnedAt));
    return <CelebrationVm>[
      for (final ub in pending)
        if (db.badges.get(ub.badgeId) case final badge?)
          CelebrationVm(
            badge: badge,
            xpGained: db.xpEvents
                .where((x) => x.userId == id && !x.createdAt.isBefore(ub.earnedAt.subtract(const Duration(minutes: 1))))
                .fold<int>(0, (a, x) => a + x.amount),
            totalXp: p?.xp ?? 0,
            questName:
                db.quests.firstWhere((q) => q.badgeId == badge.id)?.name ??
                db.quests.all.where((q) => db.userQuestProgress.get('$id|${q.id}')?.completedExperienceIds.isNotEmpty ?? false).map((q) => q.name).firstOrNull,
            cityName: badge.cityId == null ? null : db.cities.get(badge.cityId!)?.name,
          ),
    ];
  });

  @override
  Future<void> markCelebrated(String badgeId) async {
    final id = backend.meIdOrNull;
    if (id == null) return;
    db.userBadges.update('$id|$badgeId', (b) => b.copyWith(seenCelebration: true));
  }
}

// ------------------------------------------------------------------- social

class MockSocialRepository extends MockRepo implements SocialRepository {
  MockSocialRepository(super.backend, super.fns);

  static const Set<String> _tables = <String>{Tables.friendships, Tables.friendRequests, Tables.blocks, Tables.profiles};

  String _pair(String a, String b) => (a.compareTo(b) <= 0) ? '$a|$b' : '$b|$a';

  Set<String> _friendsOf(String id) => <String>{
    for (final f in db.friendships.all)
      if (f.userA == id) f.userB else if (f.userB == id) f.userA,
  };

  FriendState _state(String meId, String other) {
    if (other == meId) return FriendState.me;
    if (db.blocks.contains('$meId|$other')) return FriendState.blocked;
    if (db.friendships.contains(_pair(meId, other))) return FriendState.friends;
    if (db.friendRequests.firstWhere((r) => r.fromUserId == meId && r.toUserId == other && r.status == FriendRequestStatus.pending) != null) {
      return FriendState.requestSent;
    }
    if (db.friendRequests.firstWhere((r) => r.fromUserId == other && r.toUserId == meId && r.status == FriendRequestStatus.pending) != null) {
      return FriendState.requestReceived;
    }
    return FriendState.none;
  }

  PersonVm _person(String meId, Profile p, {String? context, String? requestId}) {
    final mine = _friendsOf(meId);
    final theirs = _friendsOf(p.id);
    final state = _state(meId, p.id);
    final reqId =
        requestId ??
        (state == FriendState.requestReceived
            ? db.friendRequests.firstWhere((r) => r.fromUserId == p.id && r.toUserId == meId && r.status == FriendRequestStatus.pending)?.id
            : state == FriendState.requestSent
            ? db.friendRequests.firstWhere((r) => r.fromUserId == meId && r.toUserId == p.id && r.status == FriendRequestStatus.pending)?.id
            : null);
    return PersonVm(profile: p, state: state, mutualCount: mine.intersection(theirs).length, context: context, requestId: reqId);
  }

  bool _hidden(String meId, Profile p) => p.isDeleted || p.fullName.isEmpty || db.blocks.contains('${p.id}|$meId');

  int _tripsTogether(String a, String b) {
    final aBookings = db.bookingGuests
        .where((g) => g.userId == a && g.status == GuestStatus.checkedIn)
        .map((g) => db.bookings.get(g.bookingId)?.slotId)
        .toSet();
    return db.bookingGuests
        .where((g) => g.userId == b && g.status == GuestStatus.checkedIn)
        .map((g) => db.bookings.get(g.bookingId)?.slotId)
        .where(aBookings.contains)
        .toSet()
        .length;
  }

  @override
  Stream<List<PersonVm>> watchFriends() => watch(_tables, () {
    final id = backend.meIdOrNull;
    if (id == null) return const <PersonVm>[];
    return <PersonVm>[
      for (final f in _friendsOf(id))
        if (db.profiles.get(f) case final p? when !_hidden(id, p))
          _person(
            id,
            p,
            context: switch (_tripsTogether(id, f)) {
              0 => '@${p.username}',
              1 => '1 trip together',
              final n => '$n trips together',
            },
          ),
    ]..sort((a, b) => a.profile.fullName.compareTo(b.profile.fullName));
  });

  @override
  Stream<List<PersonVm>> watchIncomingRequests() => watch(_tables, () {
    final id = backend.meIdOrNull;
    return <PersonVm>[
      for (final r in db.friendRequests.where(
        (r) => r.toUserId == id && r.status == FriendRequestStatus.pending,
      )..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        if (db.profiles.get(r.fromUserId) case final p? when !_hidden(id!, p)) _person(id, p, requestId: r.id, context: timeAgo(r.createdAt, now)),
    ];
  });

  @override
  Stream<List<PersonVm>> watchOutgoingRequests() => watch(_tables, () {
    final id = backend.meIdOrNull;
    return <PersonVm>[
      for (final r in db.friendRequests.where(
        (r) => r.fromUserId == id && r.status == FriendRequestStatus.pending,
      )..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        if (db.profiles.get(r.toUserId) case final p? when !_hidden(id!, p)) _person(id, p, requestId: r.id, context: 'Sent ${timeAgo(r.createdAt, now)}'),
    ];
  });

  @override
  Future<AppResult<List<PersonVm>>> searchUsername(String query) => run(() {
    final q = query.trim().toLowerCase().replaceFirst('@', '');
    if (q.length < 2) return const <PersonVm>[];
    final hits =
        db.profiles.where((p) => p.id != me && !_hidden(me, p) && (p.username.toLowerCase().startsWith(q) || p.fullName.toLowerCase().contains(q))).toList()
          ..sort((a, b) {
            final ap = a.username.toLowerCase().startsWith(q) ? 0 : 1;
            final bp = b.username.toLowerCase().startsWith(q) ? 0 : 1;
            return ap != bp ? ap.compareTo(bp) : a.fullName.compareTo(b.fullName);
          });
    return hits.take(20).map((p) => _person(me, p, context: '@${p.username}')).toList();
  });

  @override
  Future<AppResult<List<PersonVm>>> matchContacts(List<String> phoneHashes) =>
      run(() => fns.matchContacts(phoneHashes).where((p) => !_hidden(me, p)).map((p) => _person(me, p, context: 'In your contacts')).toList());

  @override
  Future<AppResult<List<PersonVm>>> peopleYouWentWith() => run(() {
    final mySlots = <String, String>{};
    for (final g in db.bookingGuests.where((g) => g.userId == me && g.status == GuestStatus.checkedIn)) {
      final b = db.bookings.get(g.bookingId);
      if (b != null) mySlots[b.slotId] = b.experienceId;
    }
    final friends = _friendsOf(me);
    final seen = <String, String>{};
    for (final b in db.bookings.where((b) => mySlots.containsKey(b.slotId))) {
      for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.userId != null && g.status == GuestStatus.checkedIn)) {
        final uid = g.userId!;
        if (uid == me || friends.contains(uid) || seen.containsKey(uid)) continue;
        final slot = db.slots.require(b.slotId);
        seen[uid] = '${db.experiences.require(mySlots[b.slotId]!).title} · ${slot.startsAt.monthYear}';
      }
    }
    return <PersonVm>[
      for (final e in seen.entries)
        if (db.profiles.get(e.key) case final p? when !_hidden(me, p)) _person(me, p, context: e.value),
    ];
  });

  @override
  Future<AppResult<FriendProfileVm>> profile(String usernameOrId) => run(() {
    final key = usernameOrId.replaceFirst('@', '');
    final p = db.profiles.get(key) ?? db.profiles.firstWhere((x) => x.username.toLowerCase() == key.toLowerCase());
    if (p == null || _hidden(me, p)) throw const AppFailure.notFound('We couldn’t find that person.');
    final person = _person(me, p);
    final visible = p.id == me || (p.friendsCanSeeTrips && person.state == FriendState.friends);
    final trips = !visible
        ? const <Experience>[]
        : (db.bookingGuests
                  .where((g) => g.userId == p.id && g.status == GuestStatus.checkedIn)
                  .map((g) => db.bookings.get(g.bookingId))
                  .whereType<Booking>()
                  .toList()
                ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)))
              .map((b) => db.experiences.require(b.experienceId))
              .fold<List<Experience>>(<Experience>[], (acc, e) => acc.any((x) => x.id == e.id) ? acc : (acc..add(e)))
              .take(6)
              .toList();
    final badges = (db.userBadges.where((b) => b.userId == p.id).toList()..sort((a, b) => b.earnedAt.compareTo(a.earnedAt)))
        .map((b) => db.badges.require(b.badgeId))
        .toList();
    return FriendProfileVm(
      person: person,
      levelName: db.levels.get('${p.levelId}')?.name ?? '',
      badges: badges,
      recentTrips: trips,
      tripsVisible: visible,
      sharedTrips: _tripsTogether(me, p.id),
    );
  });

  @override
  Future<AppResult<void>> sendRequest(String userId) => run(() => fns.sendFriendRequest(userId));

  @override
  Future<AppResult<void>> respond(String requestId, {required bool accept}) => tx(() {
    final r = db.friendRequests.require(requestId);
    if (r.toUserId != me || r.status != FriendRequestStatus.pending) throw const AppFailure.conflict('This request is no longer pending.');
    db.friendRequests.put(r.copyWith(status: accept ? FriendRequestStatus.accepted : FriendRequestStatus.ignored));
    if (accept) {
      final ids = <String>[r.fromUserId, me]..sort();
      db.friendships.put(Friendship(userA: ids[0], userB: ids[1], createdAt: now));
      fns.sendFriendRequest.notify(
        r.fromUserId,
        NotificationType.friend,
        '${backend.displayName(me).split(' ').first} accepted your request',
        'You’re now friends. Plan something together!',
        '/friend/${db.profiles.require(me).username}',
      );
    }
  });

  @override
  Future<AppResult<void>> cancelRequest(String requestId) => run(() {
    final r = db.friendRequests.require(requestId);
    if (r.fromUserId != me) throw const AppFailure.unauthorized();
    db.friendRequests.put(r.copyWith(status: FriendRequestStatus.cancelled));
  });

  @override
  Future<AppResult<void>> unfriend(String userId) => run(() => db.friendships.remove(_pair(me, userId)));

  @override
  Future<AppResult<void>> block(String userId) => tx(() {
    db.blocks.put(Block(blockerId: me, blockedId: userId, createdAt: now));
    db.friendships.remove(_pair(me, userId));
    for (final r in db.friendRequests.where(
      (r) => r.status == FriendRequestStatus.pending && ((r.fromUserId == me && r.toUserId == userId) || (r.fromUserId == userId && r.toUserId == me)),
    )) {
      db.friendRequests.put(r.copyWith(status: FriendRequestStatus.cancelled));
    }
  });

  @override
  Future<AppResult<void>> report(String userId, String reason, {String? details}) => run(
    () => db.reports.put(
      Report(id: Ids.uuid(), reporterId: me, targetType: ReportTarget.user, targetId: userId, reason: reason, details: details, status: 'open', createdAt: now),
    ),
  );

  @override
  Stream<InviteVm?> watchInvite() => watch(<String>{Tables.referrals, Tables.profiles}, () {
    final id = backend.meIdOrNull;
    final p = id == null ? null : db.profiles.get(id);
    if (p == null) return null;
    final reward = backend.configInt('referral_reward_paise', 20000);
    final refs = db.referrals.where((r) => r.referrerId == id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return InviteVm(
      code: p.referralCode,
      rewardPaise: reward,
      referrals: refs.map((r) => ReferralVm(referral: r, name: r.inviteeId == null ? 'Invited friend' : backend.displayName(r.inviteeId!))).toList(),
      earnedPaise: refs.where((r) => r.status == 'completed').fold<int>(0, (a, r) => a + r.rewardPaise),
      shareText:
          'Join me on Wanderture for offbeat local experiences! Use my code ${p.referralCode} and we both get ${Money.format(reward)} off. https://wanderture.in/invite/${p.referralCode}',
    );
  });

  @override
  Future<AppResult<void>> remindReferral(String referralId) => run(() {
    final r = db.referrals.require(referralId);
    if (r.referrerId != me) throw const AppFailure.unauthorized();
    if (r.status == 'completed') throw const AppFailure.conflict('They’ve already booked. Your credit is on its way.');
    if (r.remindedAt != null && now.difference(r.remindedAt!) < const Duration(hours: 24)) {
      throw const AppFailure.validation('You can send one reminder a day.');
    }
    db.referrals.put(r.copyWith(remindedAt: now));
  });
}

// ---------------------------------------------------------------- messaging

/// Flags phone numbers, UPI ids and "pay me directly" style messages.
String? flagReason(String body) {
  final b = body.toLowerCase();
  if (RegExp(r'(\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}').hasMatch(b)) return 'Phone number shared';
  if (RegExp(r'[a-z0-9.\-_]{2,}@(ok\w+|ybl|paytm|upi|ibl|axl)\b').hasMatch(b)) return 'UPI ID shared';
  if (RegExp(r'pay (me )?(directly|outside|in cash)|cash only|book outside|whatsapp me').hasMatch(b)) return 'Off-platform payment';
  return null;
}

class MockMessagingRepository extends MockRepo implements MessagingRepository {
  MockMessagingRepository(super.backend, super.fns);

  static const Set<String> _tables = <String>{Tables.conversations, Tables.messages};

  bool _mine(Message m, Conversation c, {required bool asHost}) {
    if (asHost) return m.senderType == MessageSenderType.host;
    return m.senderType == MessageSenderType.user && m.senderId == c.userId;
  }

  @override
  Stream<List<ConversationVm>> watchConversations({bool asHost = false}) => watch(_tables, () {
    final id = backend.meIdOrNull;
    if (id == null) return const <ConversationVm>[];
    final host = asHost ? backend.myHost : null;
    if (asHost && host == null) return const <ConversationVm>[];
    final convos = db.conversations.where((c) => c.ticketId == null && (asHost ? c.hostId == host!.id : c.userId == id));
    final out = <ConversationVm>[];
    for (final c in convos) {
      final msgs = db.messages.where((m) => m.conversationId == c.id)..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final b = c.bookingId == null ? null : db.bookings.get(c.bookingId!);
      final e = b == null ? null : db.experiences.get(b.experienceId);
      final hostRow = c.hostId == null ? null : db.hosts.get(c.hostId!);
      final title = asHost ? backend.displayName(c.userId) : (hostRow?.displayName ?? 'Host');
      out.add(
        ConversationVm(
          conversation: c,
          title: title,
          subtitle: e == null ? '' : '${e.title}${b == null ? '' : ' · ${db.slots.require(b.slotId).startsAt.dayMonth}'}',
          lastMessage: msgs.isEmpty ? null : msgs.last,
          unread: msgs.where((m) => m.readAt == null && !_mine(m, c, asHost: asHost)).length,
          avatarName: title,
        ),
      );
    }
    out.sort((a, b) => (b.conversation.lastMessageAt ?? b.conversation.createdAt).compareTo(a.conversation.lastMessageAt ?? a.conversation.createdAt));
    return out;
  });

  @override
  Stream<ThreadVm?> watchThread(String conversationId) => watch(_tables, () {
    final c = db.conversations.get(conversationId);
    final id = backend.meIdOrNull;
    if (c == null || id == null) return null;
    final host = c.hostId == null ? null : db.hosts.get(c.hostId!);
    final asHost = host != null && host.userId == id;
    final b = c.bookingId == null ? null : db.bookings.get(c.bookingId!);
    return ThreadVm(
      conversation: c,
      title: asHost ? backend.displayName(c.userId) : (host?.displayName ?? 'Wanderture'),
      messages: db.messages.where((m) => m.conversationId == c.id)..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
      myId: id,
      bookingCode: b?.code,
      experienceTitle: b == null ? null : db.experiences.get(b.experienceId)?.title,
    );
  });

  @override
  Future<AppResult<String>> threadForBooking(String bookingId) => tx(() {
    final b = backend.bookingByIdOrCode(bookingId);
    if (b == null) throw const AppFailure.notFound();
    final existing = db.conversations.firstWhere((c) => c.bookingId == b.id && c.ticketId == null);
    if (existing != null) return existing.id;
    final c = Conversation(id: Ids.uuid(), bookingId: b.id, hostId: b.hostId, userId: b.userId, createdAt: now);
    db.conversations.put(c);
    return c.id;
  });

  @override
  Future<AppResult<Message>> send(String conversationId, String body, {String? attachmentUrl, bool asHost = false}) => tx(() {
    final c = db.conversations.require(conversationId);
    final text = body.trim();
    if (text.isEmpty && attachmentUrl == null) throw const AppFailure.validation('Write a message first.');
    final reason = flagReason(text);
    final m = Message(
      id: Ids.uuid(),
      conversationId: c.id,
      senderType: asHost ? MessageSenderType.host : MessageSenderType.user,
      senderId: me,
      body: text,
      attachmentUrl: attachmentUrl,
      isFlagged: reason != null,
      flagReason: reason,
      createdAt: now,
    );
    db.messages.put(m);
    db.conversations.put(c.copyWith(lastMessageAt: now));
    final to = asHost ? c.userId : (c.hostId == null ? null : db.hosts.get(c.hostId!)?.userId);
    if (to != null) {
      fns.sendFriendRequest.notify(
        to,
        asHost ? NotificationType.trip : NotificationType.host,
        'Message from ${backend.displayName(me).split(' ').first}',
        text.isEmpty ? 'Sent a photo' : text,
        asHost ? '/messages/${c.id}' : '/host/messages/${c.id}',
      );
    }
    return m;
  });

  @override
  Future<void> markRead(String conversationId) async {
    final c = db.conversations.get(conversationId);
    final id = backend.meIdOrNull;
    if (c == null || id == null) return;
    final host = c.hostId == null ? null : db.hosts.get(c.hostId!);
    final asHost = host != null && host.userId == id;
    final unread = db.messages.where((m) => m.conversationId == c.id && m.readAt == null && !_mine(m, c, asHost: asHost));
    if (unread.isEmpty) return;
    await db.transaction(() {
      for (final m in unread) {
        db.messages.put(m.copyWith(readAt: now));
      }
    });
  }
}

// ------------------------------------------------------------ notifications

class MockNotificationRepository extends MockRepo implements NotificationRepository {
  MockNotificationRepository(super.backend, super.fns);

  List<AppNotification> _mine() {
    final id = backend.meIdOrNull;
    return db.notifications.where((n) => n.userId == id && !n.createdAt.isAfter(now))..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Stream<List<AppNotification>> watchAll() => watch(<String>{Tables.notifications}, _mine);

  @override
  Stream<int> watchUnreadCount() => watch(<String>{Tables.notifications}, () => _mine().where((n) => n.readAt == null).length);

  @override
  Future<AppResult<void>> markRead(String id) => run(() => db.notifications.update(id, (n) => n.readAt == null ? n.copyWith(readAt: now) : n), latency: false);

  @override
  Future<AppResult<void>> markAllRead() => tx(() {
    for (final n in _mine().where((n) => n.readAt == null)) {
      db.notifications.put(n.copyWith(readAt: now));
    }
  });
}

// ---------------------------------------------------------------- contacts

/// The demo phone's address book: a handful of Wanderture users (some
/// findable, some not) plus people who haven't joined yet.
class MockContactsRepository extends MockRepo implements ContactsRepository {
  MockContactsRepository(super.backend, super.fns);

  static const List<DeviceContact> _strangers = <DeviceContact>[
    DeviceContact(name: 'Mom', phoneE164: '+919820011122'),
    DeviceContact(name: 'Tanvi (college)', phoneE164: '+919820044556'),
    DeviceContact(name: 'Plumber Raju', phoneE164: '+919867001234'),
  ];

  @override
  Future<AppResult<List<DeviceContact>>> readContacts() => run(() {
    final mine = backend.meIdOrNull;
    final users = db.profiles.where((p) => p.id != mine && p.phoneE164 != null && !p.isDeleted).toList()..sort((a, b) => a.id.compareTo(b.id));
    return <DeviceContact>[for (final p in users.take(10)) DeviceContact(name: p.fullName, phoneE164: p.phoneE164!), ..._strangers];
  });
}
