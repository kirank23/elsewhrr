import '../../enums/enums.dart';
import '../mock_database.dart';

/// Squad members on each finished trip the person checked in to.
List<int> squadTogether(MockDatabase db, String userId) {
  final squads = db.squadMembers.where((m) => m.userId == userId).map((m) => m.squadId).toSet();
  final mates = db.squadMembers.where((m) => squads.contains(m.squadId)).map((m) => m.userId).toSet();
  return <int>[
    for (final g in db.bookingGuests.where((g) => g.userId == userId && g.status == GuestStatus.checkedIn))
      if (db.bookings.get(g.bookingId)?.status == BookingStatus.completed)
        db.bookingGuests.where((x) => x.bookingId == g.bookingId && x.status != GuestStatus.cancelled && mates.contains(x.userId)).length,
  ];
}
