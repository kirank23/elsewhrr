import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/social_repository.dart';
import '../mock_database.dart';
import 'function_base.dart';
import 'gamification_functions.dart';

/// `redeem_referral_code()`: a new guest enters a friend's code once and gets
/// credit straight away. The friend gets theirs at the guest's first check-in.
class ReferralFn extends MockFunction {
  ReferralFn(super.backend, this.awardXp);

  final AwardXpFn awardXp;

  @override
  String get name => 'redeem-referral-code';

  int get rewardPaise => backend.configInt('referral_reward_paise', 20000);

  DateTime get _expiry => now.add(Duration(days: backend.configInt('referral_credit_days', 90)));

  /// No paid booking and no trip yet.
  bool isNew(String userId) =>
      db.bookings.firstWhere(
            (b) =>
                b.userId == userId && (b.status == BookingStatus.confirmed || b.status == BookingStatus.completed || b.status == BookingStatus.awaitingFriends),
          ) ==
          null &&
      db.bookingGuests.firstWhere((g) => g.userId == userId && g.status == GuestStatus.checkedIn) == null;

  /// The referral [userId] joined through, if any.
  Referral? joinedWith(String userId) => db.referrals.firstWhere((r) => r.inviteeId == userId);

  FriendCodeVm redeem(String userId, String input) {
    final code = input.trim().toUpperCase();
    if (code.isEmpty) throw const AppFailure.validation('Enter your friend’s code.');
    if (joinedWith(userId) != null) throw const AppFailure.conflict('You’ve already used a friend’s code.');
    if (!isNew(userId)) throw const AppFailure.validation('Friend codes are for new guests, before their first booking.');
    final friend = db.profiles.firstWhere((p) => p.referralCode.toUpperCase() == code && !p.isDeleted);
    if (friend?.id == userId) throw const AppFailure.validation('That’s your own code. Share it with a friend instead.');
    if (friend == null || db.blocks.contains('$userId|${friend.id}') || db.blocks.contains('${friend.id}|$userId')) {
      throw const AppFailure.validation('We don’t know that code. Check it with your friend.');
    }
    final reward = rewardPaise;
    final first = friend.fullName.split(' ').first;
    db.referrals.put(Referral(id: Ids.uuid(), referrerId: friend.id, inviteeId: userId, status: 'joined', rewardPaise: reward, createdAt: now));
    db.creditLedger.put(
      CreditLedger(
        id: Ids.uuid(),
        userId: userId,
        amountPaise: reward,
        reason: CreditReason.referral,
        note: '$first’s invite code',
        expiresAt: _expiry,
        createdAt: now,
      ),
    );
    notify(friend.id, NotificationType.friend, 'A friend joined with your code', 'You get your reward after their first trip.', '/social/invite');
    return FriendCodeVm(name: first, rewardPaise: reward);
  }

  /// The friend's side, paid once.
  void onCheckIn(String userId) {
    final r = db.referrals.firstWhere((r) => r.inviteeId == userId && r.status == 'joined');
    if (r == null) return;
    db.referrals.put(r.copyWith(status: 'rewarded'));
    db.creditLedger.put(
      CreditLedger(id: Ids.uuid(), userId: r.referrerId, amountPaise: r.rewardPaise, reason: CreditReason.referral, expiresAt: _expiry, createdAt: now),
    );
    awardXp(r.referrerId, XpSource.referral, XpRules.referralCompleted, refId: r.id);
    notify(
      r.referrerId,
      NotificationType.friend,
      'You earned ${Money.format(r.rewardPaise)}',
      'Your friend finished their first trip. The credit is ready to use.',
      '/account/credits',
    );
  }
}
