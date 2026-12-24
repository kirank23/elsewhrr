import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../domain/gamification/launch_games.dart';
import '../../../domain/gamification/level_rules.dart';
import '../../../domain/gamification/streak_rules.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../../features/passport/data/mock_passport_engine.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/gamification_repository.dart';
import '../../repositories/host_repository.dart';
import '../mock_database.dart';
import 'function_base.dart';
import 'referral_functions.dart';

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

/// `check-in-guest`: QR token → status, XP, streak and Passport quests.
class CheckInGuestFn extends MockFunction {
  CheckInGuestFn(super.backend, this.awardXp, this.passport, this.referrals);

  final AwardXpFn awardXp;
  final MockPassportEngine passport;
  final ReferralFn referrals;

  @override
  String get name => 'check-in-guest';

  Future<CheckInResult> call({String? qrToken, String? guestId, bool allowEarly = false}) async {
    final guest = qrToken != null ? db.bookingGuests.firstWhere((g) => g.qrToken == qrToken.trim()) : db.bookingGuests.get(guestId ?? '');
    if (guest == null) throw const AppFailure.notFound('That ticket isn’t valid. Ask the guest to open their ticket in Bookings.');
    final booking = db.bookings.require(guest.bookingId);
    final slot = db.slots.require(booking.slotId);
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
      ({Area area, AreaMove move})? counted;
      final userId = guest.userId;
      if (userId != null) {
        xp += awardXp(userId, XpSource.checkIn, XpRules.checkIn, refId: booking.id);
        _streak(userId);
        counted = passport.onHostCheckIn(userId, booking);
        referrals.onCheckIn(userId);
      }
      // Booking completes when every active guest is checked in or a no-show.
      final others = db.bookingGuests.where((g) => g.bookingId == booking.id && g.status == GuestStatus.booked);
      if (others.isEmpty) db.bookings.put(booking.copyWith(status: BookingStatus.completed, updatedAt: now));
      final h = db.hosts.require(booking.hostId);
      db.hosts.put(h.copyWith(guestsHosted: h.guestsHosted + 1));
      return CheckInResult(
        guestName: guest.name,
        xpAwarded: xp + (counted?.move.xp ?? 0),
        areaName: counted?.area.shortName,
        areaProgress: counted?.move.label,
        stamp: counted?.move.stamp,
      );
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
