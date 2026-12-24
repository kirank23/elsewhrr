import '../../core/result.dart';
import '../models/models.dart';

abstract interface class CityRepository {
  Future<AppResult<List<City>>> cities();
  Future<AppResult<List<Neighbourhood>>> neighbourhoods(String cityId);

  /// The city the user is browsing (defaults to their home city).
  Stream<City?> watchSelectedCity();
  Future<void> selectCity(String cityId);

  /// Whether they chose to share where they are, for distances. The position
  /// itself is never stored.
  Stream<bool> watchUsesLocation();
  Future<void> setUsesLocation(bool value);
}
