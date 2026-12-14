import '../../../core/extensions/datetime_x.dart';
import '../../../domain/gamification/badge_rules.dart';
import '../../enums/enums.dart';
import '../mock_database.dart';

/// Builds badge facts from the user's checked-in experiences.
List<BadgeFact> badgeFacts(MockDatabase db, String userId) {
  final squadIds = db.squadMembers.where((m) => m.userId == userId).map((m) => m.squadId).toSet();
  final squadMates = db.squadMembers.where((m) => squadIds.contains(m.squadId)).map((m) => m.userId).toSet();
  final out = <BadgeFact>[];
  for (final g in db.bookingGuests.where((g) => g.userId == userId && g.status == GuestStatus.checkedIn)) {
    final b = db.bookings.get(g.bookingId);
    if (b == null) continue;
    final e = db.experiences.get(b.experienceId);
    final slot = db.slots.get(b.slotId);
    if (e == null || slot == null) continue;
    final guests = db.bookingGuests.where((x) => x.bookingId == b.id && x.status != GuestStatus.cancelled);
    final squadOnBooking = b.status == BookingStatus.completed ? guests.where((x) => x.userId != null && squadMates.contains(x.userId)).length : 0;
    out.add(
      BadgeFact(
        categoryId: e.categoryId,
        cityId: e.cityId,
        tags: e.tags,
        startsAtIst: slot.startsAt.ist,
        wasSplit: b.isSplit,
        squadMembersOnBooking: squadOnBooking,
      ),
    );
  }
  return out;
}
