import '../../core/result.dart';
import '../enums/enums.dart';
import '../models/models.dart';

enum FriendState { none, friends, requestSent, requestReceived, blocked, me }

class PersonVm {
  const PersonVm({required this.profile, required this.state, this.mutualCount = 0, this.context, this.requestId});

  final Profile profile;
  final FriendState state;
  final int mutualCount;

  /// e.g. "Went on Kayaking at Powai lake with you".
  final String? context;
  final String? requestId;
}

class FriendProfileVm {
  const FriendProfileVm({
    required this.person,
    required this.levelName,
    required this.recentTrips,
    required this.tripsVisible,
    required this.sharedTrips,
    this.goingNext = const <(Experience, Slot)>[],
  });

  final PersonVm person;
  final String levelName;
  final List<Experience> recentTrips;
  final bool tripsVisible;
  final int sharedTrips;

  /// Upcoming trips that can still be joined.
  final List<(Experience, Slot)> goingNext;
}

class InviteVm {
  const InviteVm({
    required this.code,
    required this.rewardPaise,
    required this.referrals,
    required this.earnedPaise,
    required this.shareText,
    this.canUseCode = false,
    this.joinedWith,
  });

  final String code;
  final int rewardPaise;
  final List<ReferralVm> referrals;
  final int earnedPaise;
  final String shareText;

  /// New here, so a friend's code still works.
  final bool canUseCode;

  /// The friend's code they used, if any.
  final FriendCodeVm? joinedWith;
}

/// A friend's code that was used: their first name and what it gave.
class FriendCodeVm {
  const FriendCodeVm({required this.name, required this.rewardPaise});

  final String name;
  final int rewardPaise;
}

class ReferralVm {
  const ReferralVm({required this.referral, required this.name});

  final Referral referral;
  final String name;
}

/// What a report is about: the words quoted back and who wrote them.
class ReportSubject {
  const ReportSubject({required this.type, required this.id, required this.name, required this.userId, this.quote, this.alreadyBlocked = false});

  final ReportTarget type;
  final String id;

  /// How the person shows up in the app.
  final String name;
  final String userId;
  final String? quote;
  final bool alreadyBlocked;
}

class BlockedPersonVm {
  const BlockedPersonVm({required this.userId, required this.name, required this.blockedAt, this.from});

  final String userId;
  final String name;
  final DateTime blockedAt;

  /// Where I was when I blocked them, when a report tells us.
  final ReportTarget? from;
}

abstract interface class SocialRepository {
  Stream<List<PersonVm>> watchFriends();
  Stream<List<PersonVm>> watchIncomingRequests();
  Stream<List<PersonVm>> watchOutgoingRequests();
  Future<AppResult<List<PersonVm>>> searchUsername(String query);

  /// Phones are hashed (SHA-256) on device; only hashes are sent.
  Future<AppResult<List<PersonVm>>> matchContacts(List<String> phoneHashes);
  Future<AppResult<List<PersonVm>>> peopleYouWentWith();
  Future<AppResult<FriendProfileVm>> profile(String usernameOrId);
  Future<AppResult<void>> sendRequest(String userId);
  Future<AppResult<void>> respond(String requestId, {required bool accept});
  Future<AppResult<void>> cancelRequest(String requestId);
  Future<AppResult<void>> unfriend(String userId);
  Future<AppResult<void>> block(String userId);
  Stream<List<BlockedPersonVm>> watchBlocked();
  Future<AppResult<void>> unblock(String userId);

  /// A review, a chat message or a person.
  Future<AppResult<ReportSubject>> reportSubject(ReportTarget type, String id);
  Future<AppResult<void>> report(ReportTarget type, String id, String reason, {String? details, bool block});
  Stream<InviteVm?> watchInvite();
  Future<AppResult<void>> remindReferral(String referralId);

  /// Adds a friend's code, once, before the first booking.
  Future<AppResult<FriendCodeVm>> redeemFriendCode(String code);
}
