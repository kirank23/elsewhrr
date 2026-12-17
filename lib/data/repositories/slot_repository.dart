import '../../core/result.dart';
import '../models/models.dart';

abstract interface class SlotRepository {
  /// Upcoming sessions for an experience (with live deals and real seats left).
  Stream<List<SlotVm>> watchSlots(String experienceId);

  /// The user's waitlist places by session, while they are waiting.
  Stream<Map<String, Waitlist>> watchWaitlist();
  Future<AppResult<void>> joinWaitlist(String slotId, int seats);
  Future<AppResult<void>> leaveWaitlist(String slotId);
}
