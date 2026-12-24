import '../../core/result.dart';

/// Global app state from config + demo faults.
class AppStatus {
  const AppStatus({required this.maintenance, required this.forceUpdate, required this.minAppVersion});

  final bool maintenance;
  final bool forceUpdate;
  final String minAppVersion;
}

/// Rows on Home that end in a "See all" card.
enum SeeAllRow {
  recent('Recently viewed'),
  all('All experiences'),
  popular('Popular experiences'),
  forYou('For you'),
  originals('Elsewhrr Originals');

  const SeeAllRow(this.label);

  final String label;

  /// The card fans out this many pictures.
  static const int maxImages = 3;
}

abstract interface class ConfigRepository {
  Stream<AppStatus> watchStatus();
  Future<AppResult<int>> intValue(String key);
  Future<AppResult<String>> stringValue(String key);
  Stream<Map<String, bool>> watchFlags();

  /// Pictures chosen in the admin panel; rows without any are left out.
  Stream<Map<SeeAllRow, List<String>>> watchSeeAllImages();

  /// INR per unit for display-only conversion.
  Future<AppResult<Map<String, double>>> exchangeRates();
}
