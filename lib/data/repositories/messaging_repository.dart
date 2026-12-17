import '../../core/result.dart';
import '../enums/enums.dart';
import '../models/models.dart';

class ConversationVm {
  const ConversationVm({
    required this.conversation,
    required this.title,
    required this.subtitle,
    this.lastMessage,
    required this.unread,
    this.avatarName,
    this.lastSender,
  });

  final Conversation conversation;
  final String title;
  final String subtitle;
  final Message? lastMessage;
  final int unread;
  final String? avatarName;

  /// "You" or a first name; null for notes from the app.
  final String? lastSender;
}

class ThreadVm {
  const ThreadVm({
    required this.conversation,
    required this.title,
    required this.messages,
    required this.myId,
    this.bookingCode,
    this.experienceTitle,
    this.startsAt,
    this.guests,
    this.going = 0,
    this.replyMinutes,
    this.names = const <String, String>{},
    this.peerUserId,
    this.blocked = false,
    this.closed = false,
  });

  final Conversation conversation;
  final String title;

  /// Oldest first, without messages from people on either side of a block.
  final List<Message> messages;
  final String myId;

  /// My booking for this trip, if there is one.
  final String? bookingCode;
  final String? experienceTitle;
  final DateTime? startsAt;
  final int? guests;

  /// People on paid bookings (trip groups).
  final int going;
  final int? replyMinutes;

  /// First names of everyone who wrote, by user id.
  final Map<String, String> names;

  /// The other person in a direct chat.
  final String? peerUserId;

  /// A block stands between me and [peerUserId]: nobody can write.
  final bool blocked;

  /// A trip group past its closing time.
  final bool closed;

  bool get isGroup => conversation.kind == ConversationKind.tripGroup;
}

abstract interface class MessagingRepository {
  /// Host inbox when [asHost]. Otherwise the guest's host chats, open trip
  /// groups and support chats.
  Stream<List<ConversationVm>> watchConversations({bool asHost});
  Stream<ThreadVm?> watchThread(String conversationId);

  /// Finds or creates the thread for a booking.
  Future<AppResult<String>> threadForBooking(String bookingId);

  /// The trip's group chat. Fails with the opening time before it opens.
  Future<AppResult<String>> groupForBooking(String bookingId);

  /// Flags phone numbers and "pay me directly" requests.
  Future<AppResult<Message>> send(String conversationId, String body, {String? attachmentUrl, bool asHost});
  Future<void> markRead(String conversationId);
}
