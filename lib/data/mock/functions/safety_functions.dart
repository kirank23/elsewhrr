import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `raise_sos`, `update_sos_location` and `mark_sos_safe`. The real backend
/// also texts the contacts; the mock only records who would be told.
class SosFn extends MockFunction {
  SosFn(super.backend);

  @override
  String get name => 'raise-sos';

  static const Duration shareFor = Duration(hours: 2);
  static const Duration window = Duration(minutes: 10);
  static const int maxInWindow = 3;

  /// The alert still sharing a location, if any.
  SosAlert? openFor(String userId) => db.sosAlerts.firstWhere((a) => a.userId == userId && a.status == SosStatus.open && a.shareUntil.isAfter(now));

  Future<SosAlert> raise({String? bookingId, double? lat, double? lng, int? accuracyM, required Set<String> contactIds, required bool notifyTeam}) async {
    final me = backend.meId;
    final booking = bookingId == null ? null : db.bookings.get(bookingId);
    if (bookingId != null) {
      final mine = booking != null && (booking.userId == me || db.bookingGuests.where((g) => g.bookingId == bookingId && g.userId == me).isNotEmpty);
      if (!mine) throw const AppFailure.unauthorized('That isn’t your booking.');
    }
    if (db.sosAlerts.where((a) => a.userId == me && a.createdAt.isAfter(now.subtract(window))).length >= maxInWindow) {
      throw const AppFailure.conflict('You’ve sent 3 alerts in 10 minutes. Call 112 for help now.');
    }
    final contacts = <String>[
      for (final c in db.emergencyContacts.where((c) => c.userId == me))
        if (contactIds.contains(c.id)) c.id,
    ];
    if (contacts.isEmpty && !notifyTeam) throw const AppFailure.validation('Pick someone to alert.');
    return db.transaction(() {
      // A new alert replaces the one before it.
      for (final a in db.sosAlerts.where((a) => a.userId == me && a.status == SosStatus.open)) {
        db.sosAlerts.put(a.copyWith(status: SosStatus.closed, shareUntil: now, resolvedAt: now, updatedAt: now));
      }
      final ticketId = notifyTeam ? _ticket(me, booking) : null;
      final alert = SosAlert(
        id: Ids.uuid(),
        userId: me,
        bookingId: bookingId,
        lat: lat,
        lng: lng,
        accuracyM: accuracyM,
        notifyContacts: contacts.isNotEmpty,
        contactIds: contacts,
        notifyTeam: notifyTeam,
        shareUntil: now.add(shareFor),
        ticketId: ticketId,
        createdAt: now,
        updatedAt: now,
      );
      db.sosAlerts.put(alert);
      return alert;
    });
  }

  String _ticket(String me, Booking? booking) {
    final t = SupportTicket(id: Ids.uuid(), userId: me, bookingId: booking?.id, topic: 'SOS alert', priority: TicketPriority.safety, createdAt: now);
    db.supportTickets.put(t);
    final c = Conversation(
      id: Ids.uuid(),
      kind: ConversationKind.support,
      bookingId: booking?.id,
      userId: me,
      ticketId: t.id,
      lastMessageAt: now,
      createdAt: now,
    );
    db.conversations.put(c);
    final trip = booking == null ? '' : ' on ${db.experiences.require(booking.experienceId).title} (${booking.code})';
    db.messages.put(
      Message(
        id: Ids.uuid(),
        conversationId: c.id,
        senderType: MessageSenderType.system,
        body: 'SOS alert from ${backend.displayName(me)}$trip. Our safety team has been told. If anyone is in danger, call 112.',
        readAt: now,
        createdAt: now,
      ),
    );
    return t.id;
  }

  Future<void> updateLocation(String alertId, double lat, double lng, int? accuracyM) async {
    final a = db.sosAlerts.get(alertId);
    if (a == null || a.userId != backend.meId || a.status != SosStatus.open || !now.isBefore(a.shareUntil)) {
      throw const AppFailure.conflict('This alert is closed.');
    }
    db.sosAlerts.put(a.copyWith(lat: lat, lng: lng, accuracyM: accuracyM, updatedAt: now));
  }

  Future<void> markSafe(String alertId) async {
    final a = db.sosAlerts.get(alertId);
    if (a == null || a.userId != backend.meId || a.status != SosStatus.open) throw const AppFailure.conflict('There’s no open alert.');
    await db.transaction(() {
      db.sosAlerts.put(a.copyWith(status: SosStatus.safe, shareUntil: now, resolvedAt: now, resolvedBy: a.userId, updatedAt: now));
      // Tells the safety team too; they close the ticket themselves.
      final c = a.ticketId == null ? null : db.conversations.firstWhere((c) => c.ticketId == a.ticketId);
      if (c == null) return;
      db.messages.put(
        Message(
          id: Ids.uuid(),
          conversationId: c.id,
          senderType: MessageSenderType.system,
          body: '${backend.displayName(a.userId).split(' ').first} marked themselves safe. Location sharing has stopped.',
          readAt: now,
          createdAt: now,
        ),
      );
      db.conversations.put(c.copyWith(lastMessageAt: now));
    });
  }
}
