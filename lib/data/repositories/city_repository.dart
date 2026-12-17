import '../../core/result.dart';
import '../models/models.dart';

abstract interface class CityRepository {
  Future<AppResult<List<City>>> cities();
  Future<AppResult<List<Neighbourhood>>> neighbourhoods(String cityId);

  /// The city the user is browsing (defaults to their home city).
  Stream<City?> watchSelectedCity();
  Future<void> selectCity(String cityId);

  /// The station the user starts from, for travel times. Null until they pick.
  Stream<String?> watchTravelFrom();
  Future<void> setTravelFrom(String? stationId);
}
