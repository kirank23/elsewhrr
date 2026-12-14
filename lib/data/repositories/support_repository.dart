import '../../core/result.dart';
import '../models/models.dart';

class HelpCenterVm {
  const HelpCenterVm({required this.topics, required this.popular, required this.openTickets});

  final Map<String, List<FaqArticle>> topics;
  final List<FaqArticle> popular;
  final List<SupportTicket> openTickets;
}

class FaqArticleVm {
  const FaqArticleVm({required this.article, required this.related, this.myVote});

  final FaqArticle article;
  final List<FaqArticle> related;
  final bool? myVote;
}

class SupportChatVm {
  const SupportChatVm({required this.ticket, required this.conversationId, required this.messages, required this.agentTyping, required this.withHuman});

  final SupportTicket ticket;
  final String conversationId;
  final List<Message> messages;
  final bool agentTyping;
  final bool withHuman;
}

class TicketVm {
  const TicketVm({required this.ticket, required this.userName, this.lastMessage, this.bookingCode});

  final SupportTicket ticket;
  final String userName;
  final Message? lastMessage;
  final String? bookingCode;
}

abstract interface class SupportRepository {
  Future<AppResult<HelpCenterVm>> helpCenter();
  Future<AppResult<List<FaqArticle>>> searchFaqs(String query);
  Future<AppResult<FaqArticleVm>> article(String id);
  Future<AppResult<void>> vote(String articleId, bool helpful);

  /// Opens (or resumes) a chat; [topic] like "safety" sets priority.
  Future<AppResult<String>> startChat({String? topic, String? bookingId});
  Stream<SupportChatVm?> watchChat(String ticketId);
  Future<AppResult<void>> sendChat(String ticketId, String body, {String? attachmentUrl, String? bookingId});
  Future<AppResult<void>> talkToPerson(String ticketId);

  // Agent side (admin support inbox).
  Stream<List<TicketVm>> watchInbox();
  Future<AppResult<void>> replyAsAgent(String ticketId, String body);
  Future<AppResult<void>> resolve(String ticketId);
}
