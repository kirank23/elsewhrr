import '../../core/result.dart';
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
    required this.badges,
    required this.recentTrips,
    required this.tripsVisible,
    required this.sharedTrips,
  });

  final PersonVm person;
  final String levelName;
  final List<AppBadge> badges;
  final List<Experience> recentTrips;
  final bool tripsVisible;
  final int sharedTrips;
}

class InviteVm {
  const InviteVm({required this.code, required this.rewardPaise, required this.referrals, required this.earnedPaise, required this.shareText});

  final String code;
  final int rewardPaise;
  final List<ReferralVm> referrals;
  final int earnedPaise;
  final String shareText;
}

class ReferralVm {
  const ReferralVm({required this.referral, required this.name});

  final Referral referral;
  final String name;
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
  Future<AppResult<void>> report(String userId, String reason, {String? details});
  Stream<InviteVm?> watchInvite();
  Future<AppResult<void>> remindReferral(String referralId);
}
