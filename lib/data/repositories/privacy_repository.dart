import '../../core/result.dart';
import '../models/models.dart';

class DeletionImpact {
  const DeletionImpact({required this.upcomingBookings, required this.creditsPaise, required this.areaQuests, required this.isHost});

  final List<Booking> upcomingBookings;
  final int creditsPaise;

  /// Passport quests done.
  final int areaQuests;
  final bool isHost;
}

abstract interface class PrivacyRepository {
  Stream<Map<String, bool>> watchConsents();
  Future<AppResult<void>> setConsent(String key, bool granted);
  Stream<List<DataExportRequest>> watchExports();
  Future<AppResult<DataExportRequest>> requestExport();

  /// The finished export: file name and JSON contents.
  Future<AppResult<(String, String)>> exportFile(String requestId);
  Future<AppResult<DeletionImpact>> deletionImpact();

  /// Cancels upcoming bookings (refund per policy) and schedules deletion in 14 days.
  Future<AppResult<DeletionRequest>> requestDeletion({required String otp, String? reason});
  Stream<DeletionRequest?> watchDeletion();
  Future<AppResult<void>> cancelDeletion();
}
