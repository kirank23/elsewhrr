import '../../core/result.dart';
import '../models/models.dart';

abstract interface class SlotRepository {
  /// Upcoming sessions for an experience (with live deals and real seats left).
  Stream<List<SlotVm>> watchSlots(String experienceId);
  Future<AppResult<void>> joinWaitlist(String slotId, int seats);
  Future<AppResult<void>> leaveWaitlist(String slotId);
}
