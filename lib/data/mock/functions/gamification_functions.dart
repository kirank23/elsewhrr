import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../domain/gamification/badge_rules.dart';
import '../../../domain/gamification/launch_games.dart';
import '../../../domain/gamification/level_rules.dart';
import '../../../domain/gamification/quest_progress.dart';
import '../../../domain/gamification/streak_rules.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/gamification_repository.dart';
import '../../repositories/host_repository.dart';
import '../mock_database.dart';
import 'badge_facts.dart';
import 'function_base.dart';

/// `award-xp`: the only way XP changes. Updates level too.
class AwardXpFn extends MockFunction {
  AwardXpFn(super.backend);

  @override
  String get name => 'award-xp';

  int call(String userId, XpSource source, int amount, {String? refId}) {
    if (amount <= 0) return 0;
    db.xpEvents.put(XpEvent(id: Ids.uuid(), userId: userId, source: source, amount: amount, refId: refId, createdAt: now));
    final p = db.profiles.require(userId);
    final xp = p.xp + amount;
    final level = LevelRules.levelFor(xp, db.levels.all);
    db.profiles.put(p.copyWith(xp: xp, levelId: level.id, updatedAt: now));
    if (level.id > p.levelId && flag(LaterGame.xpLevels.key)) {
      notify(
        userId,
        NotificationType.system,
        'Welcome to Level ${level.id}',
        'You’re now ${_article(level.name)} ${level.name}. See your new perks.',
        '/passport/levels',
      );
    }
    return amount;
  }

  String _article(String w) => 'AEIOU'.contains(w[0]) ? 'an' : 'a';
}

/// `check-in-guest`: QR token → status, XP, quest progress, neighbourhood,
/// story card, badge award and the celebration flag.
class CheckInGuestFn extends MockFunction {
  CheckInGuestFn(super.backend, this.awardXp);

  final AwardXpFn awardXp;

  @override
  String get name => 'check-in-guest';

  Future<CheckInResult> call({String? qrToken, String? guestId, bool allowEarly = false}) async {
    final guest = qrToken != null ? db.bookingGuests.firstWhere((g) => g.qrToken == qrToken.trim()) : db.bookingGuests.get(guestId ?? '');
    if (guest == null) throw const AppFailure.notFound('That ticket isn’t valid. Ask the guest to open their QR in Trips.');
    final booking = db.bookings.require(guest.bookingId);
    final slot = db.slots.require(booking.slotId);
    final e = db.experiences.require(booking.experienceId);
    final host = backend.myHost;
    if (host != null && host.id != booking.hostId && !allowEarly) {
      throw const AppFailure.validation('This ticket is for another host’s experience.');
    }
    if (guest.status == GuestStatus.cancelled) throw const AppFailure.conflict('This guest’s booking was cancelled.');
    if (booking.status != BookingStatus.confirmed && booking.status != BookingStatus.completed) {
      throw const AppFailure.conflict('This booking isn’t confirmed yet (payment pending).');
    }
    if (guest.checkedInAt != null) {
      return CheckInResult(guestName: guest.name, xpAwarded: 0, alreadyCheckedIn: true);
    }
    if (!allowEarly && slot.startsAt.difference(now) > const Duration(hours: 2)) {
      throw AppFailure.validation('Check-in opens 2 hours before the start (${slot.startsAt.dayTime}).');
    }
    return db.transaction(() async {
      db.bookingGuests.put(guest.copyWith(status: GuestStatus.checkedIn, checkedInAt: now));
      var xp = 0;
      String? questName;
      String? questProgressLabel;
      String? badgeId;
      final userId = guest.userId;
      if (userId != null) {
        xp += awardXp(userId, XpSource.checkIn, XpRules.checkIn, refId: booking.id);
        _streak(userId);
        _neighbourhood(userId, e);
        _storyCard(userId, e);
        final q = _quests(userId, e);
        questName = q.$1;
        questProgressLabel = q.$2;
        badgeId = q.$3;
        xp += q.$4;
        final activity = _activityBadges(userId);
        badgeId ??= activity;
      }
      // Booking completes when every active guest is checked in or a no-show.
      final others = db.bookingGuests.where((g) => g.bookingId == booking.id && g.status == GuestStatus.booked);
      if (others.isEmpty) db.bookings.put(booking.copyWith(status: BookingStatus.completed, updatedAt: now));
      final h = db.hosts.require(booking.hostId);
      db.hosts.put(h.copyWith(guestsHosted: h.guestsHosted + 1));
      return CheckInResult(guestName: guest.name, xpAwarded: xp, questName: questName, questProgress: questProgressLabel, badgeEarnedId: badgeId);
    });
  }

  void _streak(String userId) {
    final s = db.streaks.get(userId);
    final state = StreakState(currentMonths: s?.currentMonths ?? 0, bestMonths: s?.bestMonths ?? 0, lastMonth: s?.lastMonth, freezesLeft: s?.freezesLeft ?? 1);
    final next = StreakRules.onCheckIn(state, now);
    db.streaks.put(
      Streak(userId: userId, currentMonths: next.currentMonths, bestMonths: next.bestMonths, lastMonth: next.lastMonth, freezesLeft: next.freezesLeft),
    );
  }

  void _neighbourhood(String userId, Experience e) {
    final nb = e.neighbourhoodId;
    if (nb == null || db.userNeighbourhoods.contains('$userId|$nb')) return;
    db.userNeighbourhoods.put(UserNeighbourhood(userId: userId, neighbourhoodId: nb, firstVisitedAt: now));
  }

  void _storyCard(String userId, Experience e) {
    for (final c in db.storyCards.where((c) => c.experienceId == e.id)) {
      if (!db.userStoryCards.contains('$userId|${c.id}')) {
        db.userStoryCards.put(UserStoryCard(userId: userId, storyCardId: c.id, unlockedAt: now));
      }
    }
  }

  /// Returns (quest name, "3/4", badge id if earned, quest xp).
  (String?, String?, String?, int) _quests(String userId, Experience e) {
    String? name;
    String? label;
    String? badge;
    var xp = 0;
    for (final item in db.questItems.where((i) => i.experienceId == e.id)) {
      final q = db.quests.get(item.questId);
      if (q == null || !q.isActive || q.endsAt.isBefore(now) || q.startsAt.isAfter(now)) continue;
      final items = db.questItems.where((i) => i.questId == q.id).map((i) => i.experienceId).toList();
      final existing = db.userQuestProgress.get('$userId|${q.id}');
      final res = QuestProgress.onCheckIn(
        experienceId: e.id,
        questExperienceIds: items,
        completedIds: existing?.completedExperienceIds ?? const <String>[],
        rule: q.rule,
        requiredCount: q.requiredCount,
        alreadyCompleted: existing?.completedAt != null,
      );
      if (!res.advanced) continue;
      db.userQuestProgress.put(
        UserQuestProgress(
          userId: userId,
          questId: q.id,
          completedExperienceIds: res.completedIds,
          completedAt: res.justCompleted ? now : existing?.completedAt,
        ),
      );
      final target = QuestProgress.target(rule: q.rule, requiredCount: q.requiredCount, itemCount: items.length);
      name = q.name;
      label = '${res.completedIds.length > target ? target : res.completedIds.length}/$target';
      // A quest badge is awarded on completion; partial progress still
      // celebrates the quest's badge filling up.
      if (res.justCompleted) {
        xp += awardXp(userId, XpSource.quest, q.xpReward, refId: q.id);
        if (!db.userBadges.contains('$userId|${q.badgeId}')) {
          db.userBadges.put(UserBadge(userId: userId, badgeId: q.badgeId, earnedAt: now));
        }
        badge = q.badgeId;
        notify(userId, NotificationType.quest, 'Quest complete: ${q.name}', 'You earned the ${db.badges.require(q.badgeId).name} badge.', '/quest/${q.id}');
      } else {
        notify(userId, NotificationType.quest, '${q.name}: $label', 'Nice! ${res.completedIds.length} of $target done.', '/quest/${q.id}');
      }
    }
    return (name, label, badge, xp);
  }

  /// Activity badges from [BadgeRules]; returns the first new badge id.
  String? _activityBadges(String userId) {
    final facts = badgeFacts(db, userId);
    final earned = BadgeRules.qualifies(facts, seasonalFrom: DateTime.utc(2000), seasonalTo: DateTime.utc(2000));
    String? first;
    for (final slug in earned) {
      final badge = db.badges.firstWhere((b) => b.slug == slug);
      if (badge == null || db.userBadges.contains('$userId|${badge.id}')) continue;
      if (badge.availableTo != null && now.isAfter(badge.availableTo!)) continue;
      // Kept while the collection is off, without a fuss, so it's all there
      // when it's turned on.
      final shown = flag(LaterGame.badges.key);
      db.userBadges.put(UserBadge(userId: userId, badgeId: badge.id, earnedAt: now, seenCelebration: !shown));
      if (!shown) continue;
      notify(userId, NotificationType.quest, 'New badge: ${badge.name}', badge.description, '/passport');
      first ??= badge.id;
    }
    return first;
  }
}

/// `release-payouts`: every Friday, once two finance admins have approved the
/// batch, for sessions that ended at least 24 h
/// earlier. Hosts who aren't verified with Razorpay yet are paid once they are.
class ReleasePayoutsFn extends MockFunction {
  ReleasePayoutsFn(super.backend);

  @override
  String get name => 'release-payouts';

  /// The session ran, or the guest cancelled too late for a full refund.
  bool _earned(Payout p) {
    final b = db.bookings.get(p.bookingId);
    if (b == null) return false;
    return b.status == BookingStatus.completed || (b.status == BookingStatus.cancelledByUser && !db.slots.require(b.slotId).endsAt.isAfter(now));
  }

  bool _verified(Payout p) => db.hosts.require(p.hostId).payoutStatus == HostPayoutStatus.active;

  /// Two different finance admins approved it.
  static bool approved(Payout p) => p.approvedBy.toSet().length >= 2;

  /// A payment issue (dispute) is holding this booking's money.
  bool held(Payout p) =>
      db.paymentIssues.where((i) => i.bookingId == p.bookingId && i.kind == PaymentIssueKind.dispute && i.status != PaymentIssueStatus.resolved).isNotEmpty;

  /// Releases due payouts (or the given ones, admin override). Returns count.
  int call({List<String>? payoutIds}) {
    final due = payoutIds != null
        ? payoutIds
              .map(db.payouts.get)
              .whereType<Payout>()
              .where((p) => p.status != PayoutStatus.paid && p.status != PayoutStatus.reversed && _verified(p) && approved(p) && !held(p))
              .toList()
        : db.payouts.where((p) {
            if (p.status == PayoutStatus.paid || p.status == PayoutStatus.reversed) return false;
            return _earned(p) && _verified(p) && approved(p) && !held(p) && !p.releaseAt.isAfter(now);
          });
    for (final p in due) {
      db.payouts.put(p.copyWith(status: PayoutStatus.paid, paidAt: now, gatewayTransferId: Ids.gateway('trf')));
    }
    // Completed bookings with future release become scheduled.
    for (final p in db.payouts.where((p) => p.status == PayoutStatus.onHold)) {
      if (_earned(p)) db.payouts.put(p.copyWith(status: PayoutStatus.scheduled));
    }
    return due.length;
  }
}

/// `submit-trivia`
class SubmitTriviaFn extends MockFunction {
  SubmitTriviaFn(super.backend, this.awardXp);

  final AwardXpFn awardXp;

  @override
  String get name => 'submit-trivia';

  TriviaAnswer call(String userId, String questionId, int chosen) {
    final q = db.triviaQuestions.require(questionId);
    final existing = db.triviaAttempts.firstWhere((a) => a.questionId == questionId && a.userId == userId);
    if (existing != null) {
      return TriviaAnswer(correct: existing.isCorrect, correctIndex: q.correctIndex, explanation: q.explanation, xp: 0);
    }
    final correct = chosen == q.correctIndex;
    final dayStart = fromIst(now.ist.year, now.ist.month, now.ist.day);
    final today = db.xpEvents
        .where((x) => x.userId == userId && x.source == XpSource.trivia && !x.createdAt.isBefore(dayStart))
        .fold<int>(0, (a, x) => a + x.amount);
    final xp = XpRules.trivia(correct: correct, earnedTodayFromTrivia: today);
    db.triviaAttempts.put(TriviaAttempt(id: Ids.uuid(), questionId: questionId, userId: userId, chosenIndex: chosen, isCorrect: correct, createdAt: now));
    if (xp > 0) awardXp(userId, XpSource.trivia, xp, refId: questionId);
    return TriviaAnswer(correct: correct, correctIndex: q.correctIndex, explanation: q.explanation, xp: xp);
  }
}

/// `submit-guess`: fuzzy answer match.
class SubmitGuessFn extends MockFunction {
  SubmitGuessFn(super.backend, this.awardXp);

  final AwardXpFn awardXp;

  @override
  String get name => 'submit-guess';

  static String normalise(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (int i = 0; i < a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i + 1;
      for (int j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        cur[j + 1] = <int>[cur[j] + 1, prev[j + 1] + 1, prev[j] + cost].reduce((x, y) => x < y ? x : y);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  static bool matches(String guess, List<String> accepted) {
    final g = normalise(guess);
    if (g.isEmpty) return false;
    for (final a in accepted) {
      final n = normalise(a);
      if (g == n || g.contains(n) || (n.contains(g) && g.length >= 5)) return true;
      if (levenshtein(g, n) <= (n.length <= 6 ? 1 : 2)) return true;
    }
    return false;
  }

  GuessResult call(String userId, String gameId, String guess, int cluesUsed) {
    final game = db.guessGames.require(gameId);
    final already = db.guessAttempts.where((a) => a.gameId == gameId && a.userId == userId && a.isCorrect).isNotEmpty;
    final correct = matches(guess, <String>[game.answer, ...game.acceptedAnswers]);
    final xp = correct && !already ? awardXp(userId, XpSource.guessPlace, XpRules.guessPlace(cluesUsed), refId: gameId) : 0;
    db.guessAttempts.put(
      GuessAttempt(id: Ids.uuid(), gameId: gameId, userId: userId, guess: guess, cluesUsed: cluesUsed, isCorrect: correct, xpAwarded: xp, createdAt: now),
    );
    var credit = 0;
    if (correct && !already && cluesUsed <= 1) {
      credit = game.prizeCreditPaise;
      db.creditLedger.put(
        CreditLedger(
          id: Ids.uuid(),
          userId: userId,
          amountPaise: credit,
          reason: CreditReason.prize,
          note: 'Guess the place: solved with one clue',
          expiresAt: now.add(const Duration(days: 60)),
          createdAt: now,
        ),
      );
    }
    return GuessResult(correct: correct, xp: xp, creditPaise: credit, answer: correct ? game.answer : '');
  }
}
