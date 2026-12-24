import '../../../core/ids.dart';
import '../../../domain/trip_group_rules.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `ensure_trip_group(slot)`: opens a session's group chat the evening before
/// and keeps its members in step with the bookings. Safe to run repeatedly.
class TripGroupFn extends MockFunction {
  TripGroupFn(super.backend);

  @override
  String get name => 'ensure-trip-group';

  static const Set<BookingStatus> _going = <BookingStatus>{BookingStatus.confirmed, BookingStatus.completed};

  Conversation? groupOf(String slotId) => db.conversations.firstWhere((c) => c.kind == ConversationKind.tripGroup && c.slotId == slotId);

  /// Everyone with an account who is on a paid booking for this session.
  Set<String> guestsOf(String slotId) => <String>{
    for (final b in db.bookings.where((b) => b.slotId == slotId && _going.contains(b.status))) ...<String>[
      b.userId,
      for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.userId != null && g.status != GuestStatus.cancelled)) g.userId!,
    ],
  };

  /// Seats on paid bookings, with or without an account.
  int going(String slotId) => db.bookings.where((b) => b.slotId == slotId && _going.contains(b.status)).fold(0, (n, b) => n + b.guests);

  bool _open(Slot s) => s.status != SlotStatus.cancelled && TripGroupRules.isOpen(startsAt: s.startsAt, endsAt: s.endsAt, now: now);

  /// The job: every session whose group should be open now.
  void tick() {
    final booked = <String>{for (final b in db.bookings.where((b) => _going.contains(b.status))) b.slotId};
    for (final id in booked) {
      final s = db.slots.get(id);
      if (s != null && _open(s)) call(id);
    }
  }

  /// The group's id, or null when the session has nobody going.
  String? call(String slotId) {
    final slot = db.slots.require(slotId);
    final e = db.experiences.require(slot.experienceId);
    final guests = guestsOf(slotId);
    if (guests.isEmpty) return null;
    final host = db.hosts.require(e.hostId);
    var group = groupOf(slotId);
    if (group == null) {
      final opens = TripGroupRules.opensAt(slot.startsAt);
      group = Conversation(
        id: Ids.uuid(),
        kind: ConversationKind.tripGroup,
        hostId: e.hostId,
        slotId: slotId,
        title: '${e.title} group',
        opensAt: opens,
        closesAt: TripGroupRules.closesAt(slot.endsAt),
        lastMessageAt: opens,
        createdAt: now,
      );
      db.conversations.put(group);
      void post(MessageSenderType type, String? sender, String body, DateTime at) =>
          db.messages.put(Message(id: Ids.uuid(), conversationId: group!.id, senderType: type, senderId: sender, body: body, createdAt: at));
      post(MessageSenderType.system, null, 'Say hi to everyone going. The chat closes a day after the trip.', opens.subtract(const Duration(seconds: 1)));
      // Stands in for the host's first message in the demo.
      post(MessageSenderType.host, host.userId, 'Hi everyone! Meet me at ${e.meetingPointName}. Please come 10 minutes early.', opens);
    }
    for (final id in <String>{...guests, host.userId}) {
      final m = db.conversationMembers.get('${group.id}|$id');
      if (m == null) {
        db.conversationMembers.put(
          ConversationMember(conversationId: group.id, userId: id, joinedAt: now, lastReadAt: id == host.userId ? group.lastMessageAt : null),
        );
      } else if (m.leftAt != null) {
        db.conversationMembers.put(m.copyWith(leftAt: null));
      }
    }
    // Cancelled or moved to another date: out of the group.
    for (final m in db.conversationMembers.where((m) => m.conversationId == group!.id && m.leftAt == null)) {
      if (m.userId != host.userId && !guests.contains(m.userId)) db.conversationMembers.put(m.copyWith(leftAt: now));
    }
    return group.id;
  }
}
