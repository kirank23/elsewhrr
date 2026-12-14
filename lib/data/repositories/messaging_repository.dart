import '../../core/result.dart';
import '../models/models.dart';

class ConversationVm {
  const ConversationVm({required this.conversation, required this.title, required this.subtitle, this.lastMessage, required this.unread, this.avatarName});

  final Conversation conversation;
  final String title;
  final String subtitle;
  final Message? lastMessage;
  final int unread;
  final String? avatarName;
}

class ThreadVm {
  const ThreadVm({required this.conversation, required this.title, required this.messages, required this.myId, this.bookingCode, this.experienceTitle});

  final Conversation conversation;
  final String title;
  final List<Message> messages;
  final String myId;
  final String? bookingCode;
  final String? experienceTitle;
}

abstract interface class MessagingRepository {
  /// Host inbox when [asHost], else the customer's host threads.
  Stream<List<ConversationVm>> watchConversations({bool asHost});
  Stream<ThreadVm?> watchThread(String conversationId);

  /// Finds or creates the thread for a booking.
  Future<AppResult<String>> threadForBooking(String bookingId);

  /// Flags phone numbers and "pay me directly" requests.
  Future<AppResult<Message>> send(String conversationId, String body, {String? attachmentUrl, bool asHost});
  Future<void> markRead(String conversationId);
}
