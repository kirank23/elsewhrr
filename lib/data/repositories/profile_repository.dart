import '../../core/result.dart';
import '../models/models.dart';

/// "Me" plus a few derived facts for the profile screen.
class MeVm {
  const MeVm({
    required this.profile,
    required this.level,
    required this.nextLevel,
    required this.goldCount,
    required this.tripsCompleted,
    required this.cityName,
    this.streakMonths = 0,
  });

  final Profile profile;
  final Level level;
  final Level? nextLevel;

  /// Gold area stamps.
  final int goldCount;
  final int tripsCompleted;
  final String cityName;
  final int streakMonths;
}

abstract interface class ProfileRepository {
  Stream<MeVm?> watchMe();
  Future<AppResult<Profile>> getProfile(String userId);
  Future<AppResult<bool>> isUsernameAvailable(String username);

  /// `complete_onboarding(name, interests, city, deal_alerts)`. Records the
  /// deal-alert choice as marketing consent.
  Future<AppResult<Profile>> completeSetup({required String fullName, required String cityId, required List<String> interests, bool dealAlerts = false});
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
  });

  /// Adds a phone number to an account that has none. For now a number can't
  /// be changed once it's there.
  Future<AppResult<Profile>> addPhone({required String phone, required String otp});

  /// The product tour: due once for a new account, or again when asked for.
  Stream<bool> watchTourDue();
  Future<void> setTourDue(bool due);

  Stream<List<EmergencyContact>> watchEmergencyContacts();
  Future<AppResult<EmergencyContact>> addEmergencyContact({required String name, required String phone, String? relation, bool shareTripPlans});
  Future<AppResult<void>> removeEmergencyContact(String id);
  Future<AppResult<void>> setShareTripPlans(String id, bool value);

  Stream<NotificationPreference?> watchNotificationPreferences();
  Future<AppResult<void>> updateNotificationPreferences(NotificationPreference prefs);
}
