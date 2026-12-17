import '../../core/result.dart';
import '../models/models.dart';

/// Where the phone is right now.
class DevicePosition {
  const DevicePosition({required this.lat, required this.lng, this.accuracyM});

  final double lat;
  final double lng;
  final int? accuracyM;
}

/// Reads the phone's location (after asking permission). Real implementation:
/// a location plugin; mock: a spot near the next meeting point.
abstract interface class LocationRepository {
  Future<AppResult<DevicePosition>> current();
}

abstract interface class SafetyRepository {
  /// My alert that is still sharing a location, or null.
  Stream<SosAlert?> watchOpenAlert();

  /// `raise_sos()`. [position] is null when the phone can't find itself: the
  /// alert still goes out.
  Future<AppResult<SosAlert>> raiseSos({String? bookingId, DevicePosition? position, required Set<String> contactIds, required bool notifyTeam});

  /// `update_sos_location()`.
  Future<AppResult<void>> updateSosLocation(String alertId, DevicePosition position);

  /// `mark_sos_safe()`.
  Future<AppResult<void>> markSosSafe(String alertId);
}
