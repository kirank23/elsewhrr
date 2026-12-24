import '../domain/area_progress.dart';
import '../domain/check_in.dart';
import '../domain/city_map.dart';

/// The area map. Cities and areas are named by slug, as in the map files.
/// Methods throw `AppFailure`.
abstract interface class PassportRepository {
  /// Shapes; cached after the first load.
  Future<CityMap> cityMap(String cityId);

  /// Every area's status and progress. Works signed out, with no progress.
  Future<CityPassport> cityPassport(String cityId);

  Future<AreaDetail> area(String areaId);

  /// Self-guided quests only. Booked ones count when the host checks you in.
  Future<CheckInResult> checkIn(CheckInRequest request);

  /// Gold stamps, newest first.
  Future<List<AreaStamp>> stamps();

  /// The gold screen was shown, so it isn't shown again.
  Future<void> markCelebrated(String areaId);

  /// Areas and out-of-season quests the person asked to hear about, by id.
  Future<Set<String>> reminders();
  Future<void> remindAboutArea(String areaId);
  Future<void> remindAboutQuest(String questId);

  Future<String?> cityVote();
  Future<void> voteForCity(String cityName);

  /// Fires when progress, areas or the signed-in person change.
  Stream<void> get changes;
}
