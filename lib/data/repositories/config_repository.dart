import '../../core/result.dart';

/// Global app state from config + demo faults.
class AppStatus {
  const AppStatus({required this.maintenance, required this.forceUpdate, required this.minAppVersion});

  final bool maintenance;
  final bool forceUpdate;
  final String minAppVersion;
}

abstract interface class ConfigRepository {
  Stream<AppStatus> watchStatus();
  Future<AppResult<int>> intValue(String key);
  Future<AppResult<String>> stringValue(String key);
  Stream<Map<String, bool>> watchFlags();

  /// INR per unit for display-only conversion.
  Future<AppResult<Map<String, double>>> exchangeRates();
}
