import '../../../core/extensions/datetime_x.dart';
import '../../../core/extensions/host_x.dart';
import '../../../domain/trip_reminder.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'function_base.dart';
import 'trip_group_functions.dart';

/// `send-trip-reminders`: tells each guest with an account about a trip once,
/// at [TripReminder.at]. The real backend also sends the organiser a WhatsApp
/// message when `bookings.whatsapp_reminder` is on; nothing is sent here.
class TripReminderFn extends MockFunction {
  TripReminderFn(super.backend);

  @override
  String get name => 'send-trip-reminders';

  void tick() {
    for (final b in db.bookings.where((b) => b.status == BookingStatus.confirmed)) {
      final s = db.slots.get(b.slotId);
      if (s == null || s.status == SlotStatus.cancelled || !now.isBefore(s.startsAt)) continue;
      final at = TripReminder.at(s.startsAt, bookedAt: b.createdAt);
      if (at == null || now.isBefore(at)) continue;
      final link = '/booking/${b.code}/trip-day';
      final e = db.experiences.require(b.experienceId);
      final today = s.startsAt.isSameIstDay(now);
      final place = e.isMystery ? 'Check the app for your meeting point.' : 'Meet at ${e.meetingPointName}.';
      final bring = e.whatToBring.isEmpty ? '' : ' Bring: ${e.whatToBring.join(', ')}.';
      for (final id in _guests(b)) {
        if (!(db.notificationPreferences.get(id)?.tripReminders ?? true)) continue;
        // After [at], so moving to another date sends a new one.
        final sent = db.notifications.firstWhere((n) => n.userId == id && n.deepLink == link && n.type == NotificationType.trip && !n.createdAt.isBefore(at));
        if (sent == null) notify(id, NotificationType.trip, '${today ? 'Today' : 'Tomorrow'}, ${s.startsAt.time}: ${e.title}', '$place$bring', link);
      }
    }
  }

  void hostLate(Slot s) {
    final e = db.experiences.require(s.experienceId);
    final host = db.hosts.require(e.hostId);
    for (final id in TripGroupFn(backend).guestsOf(s.id)) {
      final b = db.bookings.firstWhere((b) => b.slotId == s.id && b.status == BookingStatus.confirmed && _guests(b).contains(id));
      if (b == null) continue;
      notify(id, NotificationType.trip, '${host.shortName} is running late', 'Check the group chat for the new time.', '/booking/${b.code}/trip-day');
    }
  }

  Set<String> _guests(Booking b) => <String>{
    b.userId,
    for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.userId != null && g.status != GuestStatus.cancelled)) g.userId!,
  };
}
