import 'dart:async';
import 'dart:convert';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/paging.dart';
import '../../../core/result.dart';
import '../../../domain/broadcast/weekend_drop_rules.dart';
import '../../../domain/commission/host_link.dart';
import '../../../domain/deals/deal_rules.dart';
import '../../../domain/discovery/ranking.dart';
import '../../../domain/hosts/onboarding_steps.dart';
import '../../../domain/payouts/payout_schedule.dart';
import '../../../domain/promos/promo_validator.dart';
import '../../../features/passport/domain/area_progress.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/admin_repository.dart';
import '../../repositories/config_repository.dart';
import '../../repositories/legal_repository.dart';
import '../../repositories/privacy_repository.dart';
import '../../repositories/safety_repository.dart';
import '../../repositories/support_repository.dart';
import '../mock_database.dart';
import '../seed/seed_builder.dart';
import 'mock_repo.dart';

// ------------------------------------------------------------------ support

class MockSupportRepository extends MockRepo implements SupportRepository {
  MockSupportRepository(super.backend, super.fns);

  /// Ticket ids with a typing indicator showing.
  final Set<String> _typing = <String>{};

  /// How long the assistant / agent "types" before replying.
  Duration assistantDelay = const Duration(milliseconds: 1200);
  Duration agentDelay = const Duration(milliseconds: 2500);

  static const Set<String> _tables = <String>{Tables.supportTickets, Tables.messages, Tables.conversations, 'support_typing'};

  @override
  Future<AppResult<HelpCenterVm>> helpCenter() => run(() {
    final topics = <String, List<FaqArticle>>{};
    for (final a in db.faqArticles.all..sort((a, b) => a.title.compareTo(b.title))) {
      topics.putIfAbsent(a.topic, () => <FaqArticle>[]).add(a);
    }
    final id = backend.meIdOrNull;
    return HelpCenterVm(
      topics: topics,
      popular: db.faqArticles.where((a) => a.isPopular)..sort((a, b) => b.helpfulYes.compareTo(a.helpfulYes)),
      openTickets: id == null
          ? const <SupportTicket>[]
          : (db.supportTickets.where((t) => t.userId == id && t.status != TicketStatus.resolved)..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
    );
  });

  @override
  Future<AppResult<List<FaqArticle>>> searchFaqs(String query) => run(() {
    final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 1).toList();
    if (words.isEmpty) return const <FaqArticle>[];
    int score(FaqArticle a) {
      final t = a.title.toLowerCase();
      final b = a.bodyMd.toLowerCase();
      return words.fold<int>(0, (s, w) => s + (t.contains(w) ? 3 : 0) + (b.contains(w) ? 1 : 0));
    }

    final hits = db.faqArticles.where((a) => score(a) > 0)..sort((a, b) => score(b).compareTo(score(a)));
    return hits.take(10).toList();
  }, latency: false);

  @override
  Future<AppResult<FaqArticleVm>> article(String id) => run(() {
    final a = db.faqArticles.get(id);
    if (a == null) throw const AppFailure.notFound('This article was removed.');
    final me = backend.meIdOrNull;
    final related = <FaqArticle>[for (final r in a.relatedIds) ?db.faqArticles.get(r)];
    if (related.isEmpty) related.addAll(db.faqArticles.where((x) => x.topic == a.topic && x.id != a.id).take(3));
    return FaqArticleVm(article: a, related: related, myVote: me == null ? null : db.faqVotes.get('$id|$me')?.helpful);
  });

  @override
  Future<AppResult<void>> vote(String articleId, bool helpful) => tx(() {
    final a = db.faqArticles.require(articleId);
    final key = '$articleId|$me';
    final prev = db.faqVotes.get(key);
    var yes = a.helpfulYes;
    var no = a.helpfulNo;
    if (prev != null) {
      if (prev.helpful) {
        yes--;
      } else {
        no--;
      }
    }
    if (helpful) {
      yes++;
    } else {
      no++;
    }
    db.faqVotes.put(FaqVote(articleId: articleId, userId: me, helpful: helpful));
    db.faqArticles.put(a.copyWith(helpfulYes: yes, helpfulNo: no));
  });

  bool _isSafety(String text) => RegExp(r'unsafe|harass|emergency|hurt|injur|safety|scared|assault').hasMatch(text.toLowerCase());

  @override
  Future<AppResult<String>> startChat({String? topic, String? bookingId}) => tx(() {
    final t = SupportTicket(
      id: Ids.uuid(),
      userId: me,
      bookingId: bookingId,
      topic: topic ?? 'General question',
      priority: _isSafety(topic ?? '') ? TicketPriority.safety : TicketPriority.normal,
      createdAt: now,
    );
    db.supportTickets.put(t);
    final c = Conversation(
      id: Ids.uuid(),
      kind: ConversationKind.support,
      bookingId: bookingId,
      userId: me,
      ticketId: t.id,
      lastMessageAt: now,
      createdAt: now,
    );
    db.conversations.put(c);
    db.messages.put(
      Message(
        id: Ids.uuid(),
        conversationId: c.id,
        senderType: MessageSenderType.assistant,
        body:
            'Hi ${backend.displayName(me).split(' ').first}! I’m the Elsewhrr assistant. Ask me anything about bookings, refunds, split payments or your trips. You can talk to a person any time.',
        createdAt: now,
      ),
    );
    return t.id;
  });

  SupportChatVm? _chat(String ticketId) {
    final t = db.supportTickets.get(ticketId);
    if (t == null) return null;
    final c = db.conversations.firstWhere((c) => c.ticketId == t.id);
    if (c == null) return null;
    return SupportChatVm(
      ticket: t,
      conversationId: c.id,
      messages: db.messages.where((m) => m.conversationId == c.id)..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
      agentTyping: _typing.contains(t.id),
      withHuman: t.assignedTo != null || t.status == TicketStatus.waitingOnAgent,
    );
  }

  @override
  Stream<SupportChatVm?> watchChat(String ticketId) => watch(_tables, () => _chat(ticketId));

  void _setTyping(String ticketId, bool on) {
    if (on) {
      _typing.add(ticketId);
    } else {
      _typing.remove(ticketId);
    }
    db.notify(<String>{'support_typing'});
  }

  @override
  Future<AppResult<void>> sendChat(String ticketId, String body, {String? attachmentUrl, String? bookingId}) => run(() async {
    final vm = _chat(ticketId);
    if (vm == null) throw const AppFailure.notFound();
    final text = body.trim();
    if (text.isEmpty && attachmentUrl == null) throw const AppFailure.validation('Write a message first.');
    final userId = me;
    await db.transaction(() {
      db.messages.put(
        Message(
          id: Ids.uuid(),
          conversationId: vm.conversationId,
          senderType: MessageSenderType.user,
          senderId: userId,
          body: text,
          attachmentUrl: attachmentUrl,
          createdAt: now,
        ),
      );
      db.conversations.update(vm.conversationId, (c) => c.copyWith(lastMessageAt: now));
      var t = vm.ticket;
      if (bookingId != null && t.bookingId == null) t = t.copyWith(bookingId: bookingId);
      if (_isSafety(text)) t = t.copyWith(priority: TicketPriority.safety, status: TicketStatus.waitingOnAgent);
      if (vm.withHuman) t = t.copyWith(status: TicketStatus.waitingOnAgent);
      db.supportTickets.put(t);
    });
    if (vm.withHuman) return;
    _setTyping(ticketId, true);
    unawaited(
      Future<void>.delayed(assistantDelay, () async {
        final t = db.supportTickets.get(ticketId);
        if (t == null) return _setTyping(ticketId, false);
        final reply = fns.supportAssistantReply(userId, text.isEmpty ? 'photo' : text, bookingId: bookingId ?? t.bookingId);
        await db.transaction(() {
          db.messages.put(
            Message(id: Ids.uuid(), conversationId: vm.conversationId, senderType: MessageSenderType.assistant, body: reply, createdAt: backend.now),
          );
          db.conversations.update(vm.conversationId, (c) => c.copyWith(lastMessageAt: backend.now));
        });
        _setTyping(ticketId, false);
      }),
    );
  }, latency: false);

  @override
  Future<AppResult<void>> talkToPerson(String ticketId) => run(() async {
    final vm = _chat(ticketId);
    if (vm == null) throw const AppFailure.notFound();
    if (vm.withHuman) return;
    final userId = me;
    await db.transaction(() {
      db.supportTickets.put(vm.ticket.copyWith(status: TicketStatus.waitingOnAgent, assignedTo: SeedIds.priya));
      db.messages.put(
        Message(
          id: Ids.uuid(),
          conversationId: vm.conversationId,
          senderType: MessageSenderType.system,
          body: 'Connecting you to a person from our team…',
          createdAt: now,
        ),
      );
    });
    _setTyping(ticketId, true);
    unawaited(
      Future<void>.delayed(agentDelay, () async {
        await db.transaction(() {
          db.messages.put(
            Message(
              id: Ids.uuid(),
              conversationId: vm.conversationId,
              senderType: MessageSenderType.agent,
              senderId: SeedIds.priya,
              body:
                  'Hi ${backend.displayName(userId).split(' ').first}, I’m Priya from Elsewhrr support. I’ve read your chat. Give me a minute to look into this.',
              createdAt: backend.now,
            ),
          );
          db.conversations.update(vm.conversationId, (c) => c.copyWith(lastMessageAt: backend.now));
        });
        _setTyping(ticketId, false);
      }),
    );
  }, latency: false);

  @override
  Stream<List<TicketVm>> watchInbox() => watch(_tables, () {
    final rows =
        db.supportTickets.all.map((t) {
          final c = db.conversations.firstWhere((c) => c.ticketId == t.id);
          final msgs = c == null ? const <Message>[] : (db.messages.where((m) => m.conversationId == c.id)..sort((a, b) => a.createdAt.compareTo(b.createdAt)));
          return TicketVm(
            ticket: t,
            userName: backend.displayName(t.userId),
            lastMessage: msgs.isEmpty ? null : msgs.last,
            bookingCode: t.bookingId == null ? null : db.bookings.get(t.bookingId!)?.code,
          );
        }).toList()..sort((a, b) {
          int rank(TicketVm v) => v.ticket.status == TicketStatus.resolved
              ? 3
              : (v.ticket.priority == TicketPriority.safety ? 0 : (v.ticket.priority == TicketPriority.high ? 1 : 2));
          final r = rank(a).compareTo(rank(b));
          return r != 0 ? r : b.ticket.createdAt.compareTo(a.ticket.createdAt);
        });
    return rows;
  });

  @override
  Future<AppResult<void>> replyAsAgent(String ticketId, String body) => tx(() {
    if (!(backend.session?.isAdmin ?? false)) throw const AppFailure.unauthorized('Support staff only.');
    final t = db.supportTickets.require(ticketId);
    final c = db.conversations.firstWhere((c) => c.ticketId == t.id);
    if (c == null) throw const AppFailure.notFound();
    if (body.trim().isEmpty) throw const AppFailure.validation('Write a reply first.');
    db.messages.put(Message(id: Ids.uuid(), conversationId: c.id, senderType: MessageSenderType.agent, senderId: me, body: body.trim(), createdAt: now));
    db.conversations.put(c.copyWith(lastMessageAt: now));
    db.supportTickets.put(t.copyWith(status: TicketStatus.waitingOnUser, assignedTo: t.assignedTo ?? me));
    fns.createDeal.notify(t.userId, NotificationType.system, 'Support replied', body.trim(), '/help/chat/${t.id}');
    fns.createDeal.audit('support.reply', 'support_tickets', t.id);
  });

  @override
  Future<AppResult<void>> resolve(String ticketId) => tx(() {
    if (!(backend.session?.isAdmin ?? false)) throw const AppFailure.unauthorized('Support staff only.');
    final t = db.supportTickets.require(ticketId);
    db.supportTickets.put(t.copyWith(status: TicketStatus.resolved, resolvedAt: now));
    fns.createDeal.audit('support.resolve', 'support_tickets', t.id);
  });
}

// -------------------------------------------------------------------- legal

class MockLegalRepository extends MockRepo implements LegalRepository {
  MockLegalRepository(super.backend, super.fns);

  List<LegalDocument> _latest() {
    final byType = <LegalDocType, LegalDocument>{};
    for (final d in db.legalDocuments.all) {
      if (d.publishedAt.isAfter(now)) continue;
      final cur = byType[d.type];
      if (cur == null || d.version > cur.version) byType[d.type] = d;
    }
    return LegalDocType.values.map((t) => byType[t]).whereType<LegalDocument>().toList();
  }

  @override
  Future<AppResult<List<LegalDocument>>> latest() => run(_latest);

  @override
  Future<AppResult<LegalDocument>> document(LegalDocType type) =>
      run(() => _latest().firstWhere((d) => d.type == type, orElse: () => throw const AppFailure.notFound('This document isn’t available.')));

  @override
  Future<AppResult<void>> acceptAll() => tx(() {
    for (final d in _latest()) {
      db.legalAcceptances.put(LegalAcceptance(userId: me, documentId: d.id, acceptedAt: now));
    }
  });

  @override
  Future<AppResult<bool>> needsAcceptance() => run(() {
    final id = backend.meIdOrNull;
    if (id == null) return false;
    return _latest().where((d) => d.type == LegalDocType.terms || d.type == LegalDocType.privacy).any((d) => !db.legalAcceptances.contains('$id|${d.id}'));
  }, latency: false);
}

// ------------------------------------------------------------------ privacy

class MockPrivacyRepository extends MockRepo implements PrivacyRepository {
  MockPrivacyRepository(super.backend, super.fns);

  static const Map<String, bool> defaults = <String, bool>{
    'personalised_recommendations': true,
    'analytics': true,
    'marketing_whatsapp': false,
    'location_on_trip_day': true,
    'share_trips_with_emergency_contacts': true,
  };

  @override
  Stream<Map<String, bool>> watchConsents() => watch(<String>{Tables.consents}, () {
    final id = backend.meIdOrNull;
    return <String, bool>{...defaults, for (final c in db.consents.where((c) => c.userId == id)) c.key: c.granted};
  });

  @override
  Future<AppResult<void>> setConsent(String key, bool granted) =>
      run(() => db.consents.put(Consent(userId: me, key: key, granted: granted, updatedAt: now)), latency: false);

  @override
  Stream<List<DataExportRequest>> watchExports() => watch(<String>{Tables.dataExportRequests}, () {
    final id = backend.meIdOrNull;
    return db.dataExportRequests.where((r) => r.userId == id)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  @override
  Future<AppResult<DataExportRequest>> requestExport() => run(() {
    final pending = db.dataExportRequests.where((r) => r.userId == me && (r.status == ExportStatus.requested || r.status == ExportStatus.processing));
    if (pending.isNotEmpty) throw const AppFailure.conflict('Your export is already being prepared.');
    return fns.requestDataExport();
  });

  @override
  Future<AppResult<(String, String)>> exportFile(String requestId) => run(() {
    final r = db.dataExportRequests.get(requestId);
    if (r == null || r.userId != me) throw const AppFailure.notFound();
    if (r.status != ExportStatus.ready) throw const AppFailure.conflict('Your data isn’t ready yet.');
    final bookings = db.bookings.where((b) => b.userId == me);
    final ids = <String>{for (final b in bookings) b.id};
    final chats = <String>{for (final c in db.conversations.where((c) => c.userId == me)) c.id};
    final data = <String, Object>{
      'exported_at': r.completedAt!.toIso8601String(),
      'profile': db.profiles.require(me).toJson(),
      'emergency_contacts': <Object>[for (final c in db.emergencyContacts.where((c) => c.userId == me)) c.toJson()],
      'bookings': <Object>[for (final b in bookings) b.toJson()],
      'payments': <Object>[for (final p in db.payments.where((p) => ids.contains(p.bookingId))) p.toJson()],
      'reviews': <Object>[for (final x in db.reviews.where((x) => x.userId == me)) x.toJson()],
      'passport': <String, Object>{
        'quests': <Object>[for (final c in db.userAreaQuestCompletions.where((c) => c.userId == me)) c.toJson()],
        'stamps': <Object>[for (final s in db.userAreaStamps.where((s) => s.userId == me)) s.toJson()],
        'reminders': <Object>[for (final r in db.passportReminders.where((r) => r.userId == me)) r.toJson()],
        'city_votes': <Object>[for (final v in db.cityVotes.where((v) => v.userId == me)) v.toJson()],
      },
      // Only my own words: the other side's messages are their data.
      'messages': <Object>[
        for (final m in db.messages.where((m) => m.senderId == me || (chats.contains(m.conversationId) && m.senderType == MessageSenderType.user))) m.toJson(),
      ],
    };
    return (r.fileUrl ?? 'elsewhrr-export.json', const JsonEncoder.withIndent('  ').convert(data));
  });

  @override
  Future<AppResult<DeletionImpact>> deletionImpact() => run(() {
    final upcoming = db.bookings.where(
      (b) =>
          b.userId == me &&
          (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends || b.status == BookingStatus.pendingPayment) &&
          db.slots.require(b.slotId).startsAt.isAfter(now),
    );
    return DeletionImpact(
      upcomingBookings: upcoming,
      creditsPaise: backend.creditBalance(me),
      areaQuests: db.userAreaQuestCompletions.where((c) => c.userId == me).length,
      isHost: backend.myHost != null,
    );
  });

  @override
  Future<AppResult<DeletionRequest>> requestDeletion({required String otp, String? reason}) => run(() {
    if (otp.trim() != '123456') throw const AppFailure.validation('That code isn’t right.', code: 'otp_wrong');
    if (db.deletionRequests.firstWhere((d) => d.userId == me && d.status == DeletionStatus.scheduled) != null) {
      throw const AppFailure.conflict('Deletion is already scheduled.');
    }
    return fns.requestAccountDeletion(reason: reason);
  });

  @override
  Stream<DeletionRequest?> watchDeletion() => watch(<String>{
    Tables.deletionRequests,
  }, () => db.deletionRequests.firstWhere((d) => d.userId == backend.meIdOrNull && d.status == DeletionStatus.scheduled));

  @override
  Future<AppResult<void>> cancelDeletion() => run(() {
    final d = db.deletionRequests.firstWhere((d) => d.userId == me && d.status == DeletionStatus.scheduled);
    if (d == null) throw const AppFailure.notFound('No deletion is scheduled.');
    db.deletionRequests.put(d.copyWith(status: DeletionStatus.cancelled));
  });
}

// ------------------------------------------------------------------- config

class MockConfigRepository extends MockRepo implements ConfigRepository {
  MockConfigRepository(super.backend, super.fns);

  @override
  Stream<AppStatus> watchStatus() async* {
    AppStatus status() => AppStatus(
      maintenance: backend.fault.settings.maintenance,
      forceUpdate: backend.fault.settings.forceUpdate,
      minAppVersion: backend.configString('min_app_version', '1.0.0'),
    );
    yield status();
    yield* backend.fault.stream.map((_) => status());
  }

  @override
  Future<AppResult<int>> intValue(String key) => run(() {
    final v = db.appConfig.get(key)?.value;
    if (v is! num) throw AppFailure.notFound('Missing config $key');
    return v.toInt();
  }, latency: false);

  @override
  Future<AppResult<String>> stringValue(String key) =>
      run(() => '${db.appConfig.get(key)?.value ?? (throw AppFailure.notFound('Missing config $key'))}', latency: false);

  @override
  Stream<Map<SeeAllRow, List<String>>> watchSeeAllImages() => watch(<String>{Tables.appConfig}, () => backend.seeAllImages);

  @override
  Stream<Map<String, bool>> watchFlags() => watch(<String>{Tables.featureFlags}, () => <String, bool>{for (final f in db.featureFlags.all) f.key: f.enabled});

  @override
  Future<AppResult<Map<String, double>>> exchangeRates() =>
      run(() => <String, double>{'INR': 1, for (final r in db.exchangeRates.all) r.currency: r.inrPerUnit}, latency: false);
}

// -------------------------------------------------------------------- admin

class MockAdminRepository extends MockRepo implements AdminRepository {
  MockAdminRepository(super.backend, super.fns);

  void _admin({bool finance = false}) {
    final s = backend.session;
    if (s == null || !s.isAdmin) throw const AppFailure.unauthorized('Admins only.');
    if (finance && !s.isFinanceAdmin) throw const AppFailure.unauthorized('Only finance admins can do this.');
  }

  void _audit(String action, String type, String id, {Map<String, dynamic>? before, Map<String, dynamic>? after}) =>
      fns.adminReviewListing.audit(action, type, id, before: before, after: after);

  bool _paid(Booking b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.completed;

  @override
  Future<AppResult<AdminOverviewVm>> overview() => run(() {
    _admin();
    final hostsWithSlots = db.experiences.where((e) => e.status == ExperienceStatus.live || e.status == ExperienceStatus.inReview).map((e) => e.hostId).toSet();
    return AdminOverviewVm(
      activeHosts: hostsWithSlots.length,
      pendingReviews: db.listingReviews.where((r) => r.status == ListingReviewStatus.pending).length,
      pendingApplications: db.hostApplications
          .where((a) => a.status == HostApplicationStatus.submitted || a.status == HostApplicationStatus.trialScheduled)
          .length,
      openSafetyTickets: db.supportTickets.where((t) => t.priority == TicketPriority.safety && t.status != TicketStatus.resolved).length,
      attention: _attention(),
    );
  });

  /// A bar a day, or a month once there would be too many.
  ({bool byMonth, DateTime Function(DateTime day) bucket, List<DateTime> starts}) _buckets(DateTime from, DateTime to) {
    final byMonth = to.difference(from).inDays > 62;
    DateTime bucket(DateTime day) => byMonth ? DateTime.utc(day.year, day.month) : day;
    return (
      byMonth: byMonth,
      bucket: bucket,
      starts: <DateTime>[
        for (var d = bucket(from); !d.isAfter(to); d = byMonth ? DateTime.utc(d.year, d.month + 1) : DateTime.utc(d.year, d.month, d.day + 1)) d,
      ],
    );
  }

  @override
  Future<AppResult<SalesVm>> sales(SalesQuery query) => run(() {
    _admin();
    final from = query.from;
    // Days still to come have nothing to show.
    final to = query.to.isAfter(now.istDate) ? now.istDate : query.to;
    final (:byMonth, :bucket, :starts) = _buckets(from, to);
    final gmv = <DateTime, int>{for (final d in starts) d: 0}, count = <DateTime, int>{for (final d in starts) d: 0};
    final q = query.text.trim().toLowerCase();
    bool named(String? s) => s != null && s.toLowerCase().contains(q);
    final hosts = <String>{
      for (final h in db.hosts.all)
        if (named(h.displayName)) h.id,
    };
    final titles = <String>{
      for (final e in db.experiences.all)
        if (named(e.title)) e.id,
    };
    var total = 0, bookings = 0, commission = 0, base = 0;
    for (final b in db.bookings.all) {
      if (!_paid(b) || b.createdAt.isAfter(now)) continue;
      final day = b.createdAt.istDate;
      if (day.isBefore(from) || day.isAfter(to)) continue;
      if (q.isNotEmpty && !hosts.contains(b.hostId) && !titles.contains(b.experienceId)) continue;
      final at = bucket(day);
      gmv[at] = gmv[at]! + b.totalPaise;
      count[at] = count[at]! + 1;
      total += b.totalPaise;
      bookings++;
      commission += b.earnedCommissionPaise;
      base += b.commissionBasePaise;
    }
    return SalesVm(
      gmvPaise: total,
      bookings: bookings,
      commissionPaise: commission,
      takeRateBps: base == 0 ? 0 : commission * 10000 ~/ base,
      byMonth: byMonth,
      gmvPoints: <KpiPoint>[for (final e in gmv.entries) KpiPoint(e.key, e.value)],
      bookingPoints: <KpiPoint>[for (final e in count.entries) KpiPoint(e.key, e.value)],
    );
  });

  AttentionVm _attention() {
    final issues = db.paymentIssues.where((i) => i.status != PaymentIssueStatus.resolved);
    final disputes = issues.where((i) => i.kind == PaymentIssueKind.dispute && i.respondBy != null).toList()
      ..sort((a, b) => a.respondBy!.compareTo(b.respondBy!));
    final apps =
        db.hostApplications
            .where((a) => a.status == HostApplicationStatus.submitted || a.status == HostApplicationStatus.trialScheduled)
            .map((a) => a.createdAt)
            .toList()
          ..sort();
    final pending = db.listingReviews.where((r) => r.status == ListingReviewStatus.pending);
    final batch = _batch();
    return AttentionVm(
      paymentIssues: issues.where((i) => i.status == PaymentIssueStatus.open).length,
      disputes: disputes.length,
      nextRespondBy: disputes.firstOrNull?.respondBy,
      oldestApplication: apps.firstOrNull,
      editsToLive: pending.where((r) {
        final st = db.experiences.get(r.experienceId)?.status;
        return st == ExperienceStatus.live || st == ExperienceStatus.paused;
      }).length,
      fridayPayoutPaise: batch.totalPaise,
      payoutsReady: batch.ready.length,
      payoutsWaiting: batch.waiting,
    );
  }

  @override
  Stream<List<HostApplicationVm>> watchApplications() => watch(<String>{Tables.hostApplications}, () {
    final rows = db.hostApplications.all..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return rows.map((a) {
      final reviewed = a.status != HostApplicationStatus.submitted;
      return HostApplicationVm(
        application: a,
        applicantName: backend.displayName(a.userId),
        cityName: db.cities.get(a.cityId)?.name ?? '',
        checklist: <String, bool>{
          'Phone verified': db.profiles.get(a.userId)?.phoneE164 != null,
          'Experience described': a.about.length >= 80,
          'Social or website link': a.instagramUrl != null || a.websiteUrl != null,
          'Running 1+ year': a.yearsRunning >= 1,
          'Trial visit scheduled': a.trialVisitAt != null || (reviewed && a.status == HostApplicationStatus.approved),
        },
      );
    }).toList();
  });

  @override
  Future<AppResult<void>> scheduleTrial(String applicationId, DateTime at) => tx(() {
    _admin();
    if (!at.isAfter(now)) throw const AppFailure.validation('Pick a future date.');
    final a = db.hostApplications.require(applicationId);
    db.hostApplications.put(a.copyWith(status: HostApplicationStatus.trialScheduled, trialVisitAt: at));
    fns.createDeal.notify(
      a.userId,
      NotificationType.host,
      'Trial visit scheduled',
      'We’ll join your experience on ${at.dayTime}. See you there!',
      '/host/next-steps',
    );
    _audit('host_application.schedule_trial', 'host_applications', a.id, after: <String, dynamic>{'trial_visit_at': at.toIso8601String()});
  });

  @override
  Future<AppResult<void>> decideApplication(String applicationId, {required bool approve, String? note}) => tx(() {
    _admin();
    final a = db.hostApplications.require(applicationId);
    if (a.status == HostApplicationStatus.approved || a.status == HostApplicationStatus.rejected) throw const AppFailure.conflict('Already decided.');
    db.hostApplications.put(
      a.copyWith(status: approve ? HostApplicationStatus.approved : HostApplicationStatus.rejected, adminNote: note, decidedBy: me, decidedAt: now),
    );
    if (approve) {
      db.userRoles.put(UserRole(userId: a.userId, role: AppRole.host, grantedAt: now));
      if (db.hosts.firstWhere((h) => h.userId == a.userId) == null) {
        db.hosts.put(
          Host(
            id: Ids.uuid(),
            userId: a.userId,
            displayName: a.businessName,
            bio: a.about,
            cityId: a.cityId,
            onboardingSteps: OnboardingSteps.afterApproval,
            createdAt: now,
          ),
        );
      }
      fns.createDeal.notify(
        a.userId,
        NotificationType.host,
        'You’re an Elsewhrr host!',
        'Your application was approved. Switch to host mode in Profile to set up.',
        '/host/next-steps',
      );
    } else {
      fns.createDeal.notify(a.userId, NotificationType.host, 'Host application update', note ?? 'We can’t approve your application right now.', '/host/apply');
    }
    _audit(approve ? 'host_application.approve' : 'host_application.reject', 'host_applications', a.id, after: <String, dynamic>{'note': note});
  });

  AdminBookingVm _bookingVm(Booking b) => AdminBookingVm(
    booking: b,
    customer: db.profiles.require(b.userId),
    experienceTitle: db.experiences.get(b.experienceId)?.title ?? '',
    hostName: db.hosts.get(b.hostId)?.displayName ?? '',
    slotStart: db.slots.require(b.slotId).startsAt,
    slot: db.slots.require(b.slotId),
    refunds: db.refunds.where((r) => r.bookingId == b.id),
    payments: db.payments.where((p) => p.bookingId == b.id),
  );

  @override
  Future<AppResult<Paged<AdminBookingVm>>> searchBookings(BookingQuery query) => run(() {
    _admin();
    final q = query.text.trim().toLowerCase();
    DateTime day(Booking b) => (query.byBookedDay ? b.createdAt : db.slots.require(b.slotId).startsAt).istDate;
    // Midnights, whatever zone the picker's dates came in.
    DateTime? midnight(DateTime? d) => d == null ? null : DateTime.utc(d.year, d.month, d.day);
    final from = midnight(query.from), to = midnight(query.to);
    final dated = from != null || to != null;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final rows = db.bookings.where((b) {
      if (query.status != null && b.status != query.status) return false;
      if (dated) {
        final d = day(b);
        if ((from != null && d.isBefore(from)) || (to != null && d.isAfter(to))) return false;
      }
      if (q.isEmpty) return true;
      if (b.code.toLowerCase().contains(q)) return true;
      final p = db.profiles.get(b.userId);
      if (p == null) return false;
      if (p.fullName.toLowerCase().contains(q) || p.username.toLowerCase().contains(q)) return true;
      return digits.length >= 4 && (p.phoneE164 ?? '').contains(digits);
    }).toList();
    if (dated && !query.byBookedDay) {
      final at = <String, DateTime>{for (final b in rows) b.id: db.slots.require(b.slotId).startsAt};
      rows.sort((a, b) => at[b.id]!.compareTo(at[a.id]!));
    } else {
      rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return Paged<Booking>.of(rows, page: query.page).map(_bookingVm);
  });

  @override
  Future<AppResult<AdminBookingVm>> booking(String bookingId) => run(() {
    _admin();
    final b = backend.bookingByIdOrCode(bookingId);
    if (b == null) throw const AppFailure.notFound();
    return _bookingVm(b);
  });

  @override
  Future<AppResult<void>> manualRefund(String bookingId, int amountPaise, String reason) => tx(() {
    _admin(finance: true);
    final b = db.bookings.require(bookingId);
    final captured = db.payments.where((p) => p.bookingId == b.id && (p.status == PaymentStatus.captured || p.status == PaymentStatus.partiallyRefunded));
    final paid = captured.fold<int>(0, (a, p) => a + p.amountPaise);
    final refunded = db.refunds.where((r) => r.bookingId == b.id).fold<int>(0, (a, r) => a + r.amountPaise);
    if (amountPaise <= 0 || amountPaise % 100 != 0) throw const AppFailure.validation('Enter a whole-rupee amount.');
    if (amountPaise > paid - refunded) throw const AppFailure.validation('That’s more than what’s left to refund.');
    if (reason.trim().isEmpty) throw const AppFailure.validation('Add a reason.');
    final payment = captured.isEmpty ? null : captured.first;
    final r = Refund(
      id: Ids.uuid(),
      bookingId: b.id,
      paymentId: payment?.id,
      amountPaise: amountPaise,
      reason: 'Manual: ${reason.trim()}',
      status: RefundStatus.processed,
      gatewayRefundId: Ids.gateway('rfnd'),
      createdAt: now,
      processedAt: now,
    );
    db.refunds.put(r);
    if (payment != null) {
      db.payments.put(payment.copyWith(status: refunded + amountPaise >= paid ? PaymentStatus.refunded : PaymentStatus.partiallyRefunded));
    }
    fns.createDeal.notify(
      b.userId,
      NotificationType.payment,
      'Refund on its way',
      '₹${amountPaise ~/ 100} is being refunded for ${b.code}.',
      '/account/payments',
    );
    _audit('booking.manual_refund', 'bookings', b.id, after: <String, dynamic>{'amount_paise': amountPaise, 'reason': reason.trim()});
  });

  @override
  Stream<List<DeletionRequest>> watchDeletionRequests() =>
      watch(<String>{Tables.deletionRequests}, () => db.deletionRequests.all..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Stream<List<Report>> watchReports() => watch(<String>{Tables.reports}, () {
    return db.reports.all..sort((a, b) {
      if ((a.status == 'open') != (b.status == 'open')) return a.status == 'open' ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
  });

  @override
  Future<AppResult<void>> resolveReport(String reportId) => tx(() {
    _admin();
    final r = db.reports.require(reportId);
    db.reports.put(r.copyWith(status: 'resolved'));
    _audit('report.resolve', 'reports', r.id);
  });

  @override
  Stream<Paged<AdminPayoutVm>> watchPayouts(PayoutQuery query) => watch(<String>{Tables.payouts}, () {
    DateTime at(Payout p) => p.paidAt ?? p.releaseAt;
    final q = query.text.trim().toLowerCase();
    final rows = db.payouts.where((p) {
      if (p.status != query.status) return false;
      final d = at(p).istDate;
      if ((query.from != null && d.isBefore(query.from!)) || (query.to != null && d.isAfter(query.to!))) return false;
      if (q.isEmpty) return true;
      final b = db.bookings.require(p.bookingId);
      return b.code.toLowerCase().contains(q) ||
          (db.hosts.get(p.hostId)?.displayName ?? '').toLowerCase().contains(q) ||
          (db.experiences.get(b.experienceId)?.title ?? '').toLowerCase().contains(q);
    }).toList()..sort((a, b) => at(b).compareTo(at(a)));
    return Paged<Payout>.of(rows, page: query.page).map((p) {
      final b = db.bookings.require(p.bookingId);
      return AdminPayoutVm(
        payout: p,
        hostName: db.hosts.get(p.hostId)?.displayName ?? '',
        bookingCode: b.code,
        experienceTitle: db.experiences.get(b.experienceId)?.title ?? '',
      );
    });
  });

  /// The coming Friday's batch: earned payouts due by then, one row per host.
  PayoutBatchVm _batch() {
    final friday = PayoutSchedule.releaseAt(now, waitHours: 0);
    final me = backend.meIdOrNull;
    final due = db.payouts.where((p) => p.status == PayoutStatus.scheduled && !p.releaseAt.isAfter(friday));
    final byHost = <String, List<Payout>>{};
    for (final p in due) {
      (byHost[p.hostId] ??= <Payout>[]).add(p);
    }
    final rows = <PayoutBatchRowVm>[];
    final approvers = <String>{};
    var mine = true;
    for (final e in byHost.entries) {
      final host = db.hosts.require(e.key);
      final verified = host.payoutStatus == HostPayoutStatus.active;
      final held = e.value.where(fns.releasePayouts.held).toList();
      final going = e.value.where((p) => !held.contains(p)).toList();
      final bookings = going.map((p) => db.bookings.require(p.bookingId)).toList();
      final fee = bookings.fold<int>(0, (a, b) => a + b.commissionPaise);
      rows.add(
        PayoutBatchRowVm(
          hostId: host.id,
          hostName: host.displayName,
          sessions: bookings.map((b) => b.slotId).toSet().length,
          // What the host's price earned; the host's share is after our fee and GST on it.
          grossPaise: bookings.fold<int>(0, (a, b) => a + b.commissionBasePaise),
          feePaise: fee,
          gstPaise: bookings.fold<int>(0, (a, b) => a + b.commissionBasePaise - b.commissionPaise - b.hostSharePaise),
          payoutPaise: going.fold<int>(0, (a, p) => a + p.amountPaise),
          payoutIds: <String>[for (final p in going) p.id],
          verified: verified,
          heldPaise: held.fold<int>(0, (a, p) => a + p.amountPaise),
          heldFor: held.isEmpty ? null : db.bookings.get(held.first.bookingId)?.code,
        ),
      );
      if (verified) {
        for (final p in going) {
          approvers.addAll(p.approvedBy);
          if (!p.approvedBy.contains(me)) mine = false;
        }
      }
    }
    rows.sort((a, b) => b.payoutPaise.compareTo(a.payoutPaise));
    return PayoutBatchVm(
      friday: friday,
      cutoff: friday.subtract(Duration(hours: backend.configInt('payout_release_hours', 24))),
      rows: rows,
      approvers: <String>[for (final id in approvers) backend.displayName(id)],
      approvedByMe: rows.any((r) => r.ready) && mine,
    );
  }

  @override
  Stream<PayoutBatchVm> watchPayoutBatch() => watch(<String>{Tables.payouts, Tables.hosts, Tables.paymentIssues}, _batch);

  @override
  Future<AppResult<int>> approvePayoutBatch() => tx(() {
    _admin(finance: true);
    final batch = _batch();
    final ids = <String>[for (final r in batch.ready) ...r.payoutIds];
    if (ids.isEmpty) throw const AppFailure.validation('No payouts are ready this Friday.');
    if (batch.approvedByMe) throw const AppFailure.conflict('You’ve approved this batch. A second finance admin needs to approve it.');
    final me = backend.meId;
    for (final id in ids) {
      final p = db.payouts.require(id);
      if (!p.approvedBy.contains(me)) db.payouts.put(p.copyWith(approvedBy: <String>[...p.approvedBy, me]));
    }
    // Due ones go now; the rest on Friday morning.
    final sent = fns.releasePayouts(
      payoutIds: <String>[
        for (final id in ids)
          if (!db.payouts.require(id).releaseAt.isAfter(now)) id,
      ],
    );
    _audit('payouts.approve', 'payouts', ids.join(','), after: <String, dynamic>{'count': ids.length, 'sent': sent});
    return sent;
  });

  // ------------------------------------------------------------ payment issues

  PaymentIssueVm _issueVm(PaymentIssue i) {
    final b = i.bookingId == null ? null : db.bookings.get(i.bookingId!);
    final p = b == null ? null : db.payments.firstWhere((p) => p.bookingId == b.id);
    return PaymentIssueVm(
      issue: i,
      bookingCode: b?.code,
      guestName: b == null ? null : backend.displayName(b.userId).split(' ').first,
      experienceTitle: b == null ? null : db.experiences.get(b.experienceId)?.title,
      paymentLabel: i.kind == PaymentIssueKind.dispute && p?.method == PaymentMethodType.card ? 'Card chargeback' : null,
    );
  }

  WebhookEventVm _eventVm(WebhookEvent e) {
    final order = e.payload['order_id'] as String?;
    final refundId = e.payload['refund_id'] as String?;
    final pay = order == null ? null : db.payments.firstWhere((p) => p.gatewayOrderId == order);
    final refund = refundId == null ? null : db.refunds.get(refundId);
    final code = db.bookings.get(pay?.bookingId ?? refund?.bookingId ?? '')?.code ?? '';
    final result = switch (e.type) {
      'payment.captured' => 'Confirmed $code',
      'refund.processed' => '$code refund ${Money.format(refund?.amountPaise ?? 0)}',
      'payment.failed' => 'Seats kept on hold for retry',
      _ => e.type,
    };
    return WebhookEventVm(event: e, gatewayId: pay?.gatewayPaymentId ?? refund?.gatewayRefundId ?? e.id, result: result);
  }

  @override
  Stream<PaymentIssuesVm> watchPaymentIssues() => watch(<String>{Tables.paymentIssues, Tables.webhookEvents, Tables.payments}, () {
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    final open = db.paymentIssues.where((i) => i.status != PaymentIssueStatus.resolved)
      ..sort((a, b) => a.status != b.status ? a.status.index.compareTo(b.status.index) : a.createdAt.compareTo(b.createdAt));
    final closed = db.paymentIssues.where((i) => i.status == PaymentIssueStatus.resolved)
      ..sort((a, b) => (b.resolvedAt ?? b.createdAt).compareTo(a.resolvedAt ?? a.createdAt));
    final events = db.webhookEvents.all..sort((a, b) => b.processedAt.compareTo(a.processedAt));
    final captured = db.payments.where((p) => p.capturedAt != null && !p.capturedAt!.isBefore(today) && !p.capturedAt!.isAfter(now));
    return PaymentIssuesVm(
      issues: open.map(_issueVm).toList(),
      resolved: closed.take(5).map(_issueVm).toList(),
      events: events.take(6).map(_eventVm).toList(),
      capturedTodayPaise: captured.fold<int>(0, (a, p) => a + p.amountPaise),
      capturedToday: captured.length,
    );
  });

  @override
  Future<AppResult<void>> resolvePaymentIssue(String issueId, PaymentIssueAction action) => tx(() {
    _admin(finance: true);
    final i = db.paymentIssues.require(issueId);
    final vm = _issueVm(i);
    if (!vm.actions.contains(action)) throw const AppFailure.conflict('That isn’t possible for this issue any more.');
    final f = fns.paymentIssues;
    switch (action) {
      case PaymentIssueAction.retryRefund:
        f.retryRefund(i);
      case PaymentIssueAction.giveCredits:
        f.giveCredits(i);
      case PaymentIssueAction.sendProof:
        f.sendProof(i);
      case PaymentIssueAction.acceptAndRefund:
        f.acceptAndRefund(i);
      case PaymentIssueAction.offerAnotherDate:
        f.offerAnotherDate(i);
      case PaymentIssueAction.fetchFromGateway:
        f.fetchFromGateway(i);
      case PaymentIssueAction.markDone:
        f.markDone(i);
    }
  });

  @override
  Stream<List<PromoStatsVm>> watchPromos() => watch(<String>{Tables.appConfig, Tables.promoCodes, Tables.promoRedemptions, Tables.bookings}, () {
    final rows = db.promoCodes.where((p) => p.deletedAt == null).toList()..sort((a, b) => b.endsAt.compareTo(a.endsAt));
    return rows.map((p) {
      final reds = db.promoRedemptions.where((r) => r.promoCodeId == p.id);
      return PromoStatsVm(
        promo: p,
        redemptions: reds.length,
        discountGivenPaise: backend.promoGiven(p.id),
        spent: PromoValidator.isSpent(p, backend.promoGiven(p.id)),
        onHome: backend.promoOnHome(p.id),
        isCardOffer: backend.isCardOffer(p.id),
      );
    }).toList();
  });

  @override
  Future<AppResult<PromoCode>> savePromo(PromoCode promo) => tx(() {
    _admin();
    final code = promo.code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{4,16}$').hasMatch(code)) throw const AppFailure.validation('Codes are 4–16 letters or numbers.');
    final same = db.promoCodes.firstWhere((p) => p.code == code && p.id != promo.id);
    if (same != null) throw AppFailure.conflict(same.deletedAt == null ? 'That code already exists.' : 'That code was used before. Pick a new one.');
    if (promo.budgetPaise != null && promo.budgetPaise! < 100) throw const AppFailure.validation('Enter a budget of ₹1 or more, or leave it empty.');
    if (promo.type == PromoType.percent && ((promo.percentOff ?? 0) < 1 || (promo.percentOff ?? 0) > 90)) {
      throw const AppFailure.validation('Percent off must be 1–90.');
    }
    if (promo.type == PromoType.fixed && (promo.amountOffPaise ?? 0) <= 0) throw const AppFailure.validation('Enter an amount off.');
    if (!promo.endsAt.isAfter(promo.startsAt)) throw const AppFailure.validation('The end date must be after the start.');
    final before = db.promoCodes.get(promo.id);
    final saved = promo.copyWith(code: code, id: promo.id.isEmpty ? Ids.uuid() : promo.id);
    db.promoCodes.put(saved);
    _audit(before == null ? 'promo.create' : 'promo.update', 'promo_codes', saved.id, before: before?.toJson(), after: saved.toJson());
    return saved;
  });

  @override
  Future<AppResult<void>> setPromoActive(String id, bool active) => tx(() {
    _admin();
    final p = db.promoCodes.require(id);
    db.promoCodes.put(p.copyWith(isActive: active));
    _audit(active ? 'promo.resume' : 'promo.pause', 'promo_codes', id);
  });

  @override
  Future<AppResult<void>> deletePromo(String id) => tx(() {
    _admin();
    final p = db.promoCodes.require(id);
    if (p.requiresEntitlement) throw const AppFailure.conflict('This is someone’s gold stamp reward. Pause it instead.');
    final used = db.promoRedemptions.firstWhere((r) => r.promoCodeId == id) != null || db.bookings.firstWhere((b) => b.promoCodeId == id) != null;
    if (used) {
      db.promoCodes.put(p.copyWith(isActive: false, deletedAt: now));
    } else {
      db.promoCodes.remove(id);
    }
    _audit('promo.delete', 'promo_codes', id, before: p.toJson());
  });

  @override
  Future<AppResult<void>> setPromoOnHome(String id, bool show) => tx(() {
    _admin();
    backend.setPromoOnHome(db.promoCodes.require(id).id, show);
    _audit(show ? 'promo.show_on_home' : 'promo.hide_from_home', 'promo_codes', id);
  });

  @override
  Future<AppResult<void>> setCardOffer(String id, bool isCardOffer) => tx(() {
    _admin();
    backend.setCardOffer(db.promoCodes.require(id).id, isCardOffer);
    _audit(isCardOffer ? 'promo.card_offer' : 'promo.scratch_card', 'promo_codes', id);
  });

  @override
  Stream<bool> watchHostLinksOn() => watch(<String>{Tables.appConfig}, () => backend.hostLinksOn);

  @override
  Future<AppResult<void>> setHostLinksOn(bool on) => tx(() {
    if (!(backend.session?.isFinanceAdmin ?? false)) throw const AppFailure.unauthorized('Changing commission needs the finance admin role.');
    backend.setHostLinksOn(on);
    _audit(on ? 'host_links.on' : 'host_links.off', 'app_config', 'host_links');
  });

  @override
  Stream<bool> watchScratchCardsOn() => watch(<String>{Tables.appConfig}, () => backend.scratchCardsOn);

  @override
  Future<AppResult<void>> setScratchCardsOn(bool on) => tx(() {
    _admin();
    backend.setScratchCardsOn(on);
    _audit(on ? 'scratch_cards.on' : 'scratch_cards.off', 'app_config', 'home_offers');
  });

  @override
  Future<AppResult<void>> setSeeAllImages(SeeAllRow row, List<String> urls) => tx(() {
    _admin();
    if (urls.length > SeeAllRow.maxImages) throw const AppFailure.validation('Up to ${SeeAllRow.maxImages} pictures for each row.');
    backend.setSeeAllImages(row, urls);
    _audit('images.see_all', 'app_config', row.name, after: <String, dynamic>{'pictures': urls.length});
  });

  @override
  Stream<bool> watchDealsOnHome() => watch(<String>{Tables.appConfig}, () => backend.dealsOnHome);

  @override
  Future<AppResult<void>> setDealsOnHome(bool show) => tx(() {
    _admin();
    backend.setDealsOnHome(show);
    _audit(show ? 'deals.show_on_home' : 'deals.hide_from_home', 'app_config', 'home_offers');
  });

  @override
  Stream<List<AdminAreaVm>> watchAreas(String cityId) => watch(<String>{Tables.areas, Tables.areaQuests, Tables.experiences, Tables.appConfig}, () {
    final rows = db.areas.where((a) => a.cityId == cityId).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return <AdminAreaVm>[
      for (final a in rows)
        AdminAreaVm(
          area: a,
          isOpen: backend.areaIsOpen(a),
          offMap: db.experiences
              .where(
                (e) =>
                    e.status == ExperienceStatus.live &&
                    !e.isMystery &&
                    e.neighbourhoodId != null &&
                    db.neighbourhoods.get(e.neighbourhoodId!)?.areaId == a.id &&
                    db.areaQuests.firstWhere((q) => q.experienceId == e.id) == null,
              )
              .toList(),
          quests: db.areaQuests.where((q) => q.areaId == a.id).toList()..sort((x, y) => x.sortOrder.compareTo(y.sortOrder)),
          listings: <String, String>{
            for (final q in db.areaQuests.where((q) => q.areaId == a.id && q.experienceId != null))
              q.experienceId!: db.experiences.get(q.experienceId!)?.title ?? 'Listing removed',
          },
        ),
    ];
  });

  @override
  Stream<PassportRules> watchPassportRules() => watch(<String>{Tables.appConfig}, () => fns.passport.rules);

  @override
  Future<AppResult<void>> savePassportRules({required int bronzeAt, required int silverAt, required int goldAt, required int questsToOpen}) => tx(() {
    _admin();
    if (bronzeAt < 1 || silverAt <= bronzeAt || goldAt <= silverAt) throw const AppFailure.validation('Each stamp needs more quests than the one before.');
    if (goldAt > PassportRules.maxGold) throw const AppFailure.validation('Gold can take ${PassportRules.maxGold} quests at most.');
    if (questsToOpen < 1) throw const AppFailure.validation('An area needs at least 1 quest to open.');
    final row = db.appConfig.require('passport_rules');
    final before = Map<String, dynamic>.from(row.value as Map);
    final after = <String, dynamic>{...before, 'bronze_at': bronzeAt, 'silver_at': silverAt, 'gold_at': goldAt, 'min_non_seasonal_to_go_live': questsToOpen};
    db.appConfig.put(row.copyWith(value: after, updatedAt: now));
    fns.passport.restamp();
    _audit('passport.rules', 'app_config', row.key, before: before, after: after);
  });

  @override
  Future<AppResult<Area>> saveArea({
    String? id,
    required String cityId,
    required String name,
    String shortName = '',
    String description = '',
    required double lat,
    required double lng,
  }) => tx(() {
    _admin();
    final n = name.trim();
    if (n.length < 3) throw const AppFailure.validation('Give the area a name.');
    if (lat.abs() > 90 || lng.abs() > 180) throw const AppFailure.validation('Check the latitude and longitude.');
    if (db.areas.firstWhere((a) => a.cityId == cityId && a.id != id && a.name.toLowerCase() == n.toLowerCase()) != null) {
      throw const AppFailure.conflict('That area is already there.');
    }
    final before = id == null ? null : db.areas.require(id);
    var slug = before?.slug ?? n.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.isEmpty) slug = 'area';
    for (var i = 2, base = slug; before == null && db.areas.firstWhere((a) => a.slug == slug) != null; i++) {
      slug = '$base-$i';
    }
    final about = description.trim(), short = shortName.trim();
    final saved = db.areas.put(
      (before ??
              Area(
                id: Ids.uuid(),
                cityId: cityId,
                slug: slug,
                name: n,
                shortName: n,
                status: AreaState.live,
                sortOrder: db.areas.where((a) => a.cityId == cityId).fold<int>(-1, (m, a) => a.sortOrder > m ? a.sortOrder : m) + 1,
              ))
          .copyWith(name: n, shortName: short.isEmpty ? n : short, description: about.isEmpty ? null : about, lat: lat, lng: lng),
    );
    _audit(before == null ? 'area.create' : 'area.update', 'areas', saved.id, before: before?.toJson(), after: saved.toJson());
    return saved;
  });

  @override
  Future<AppResult<void>> setAreaOpen(String areaId, bool open) => tx(() {
    _admin();
    final a = db.areas.require(areaId);
    db.areas.put(a.copyWith(status: open ? AreaState.live : AreaState.comingSoon));
    _audit(open ? 'area.open' : 'area.close', 'areas', a.id);
  });

  @override
  Future<AppResult<AreaQuestRow>> saveAreaQuest(AreaQuestRow quest) => tx(() {
    _admin();
    if (quest.title.trim().length < 3) throw const AppFailure.validation('Give the quest a title.');
    final self = quest.kind == AreaQuestKind.selfGuided || (quest.kind == AreaQuestKind.seasonal && quest.experienceId == null);
    if (self && (quest.lat == null || quest.lng == null)) throw const AppFailure.validation('A self-guided quest needs a place to check in.');
    if ((quest.lat == null) != (quest.lng == null) || (quest.lat ?? 0).abs() > 90 || (quest.lng ?? 0).abs() > 180) {
      throw const AppFailure.validation('Check the latitude and longitude.');
    }
    if (quest.radiusM < 50 || quest.radiusM > 1000) throw const AppFailure.validation('The check-in distance must be 50 to 1000 metres.');
    final months = quest.seasonMonths ?? const <int>[];
    if (quest.kind == AreaQuestKind.seasonal ? months.isEmpty : months.isNotEmpty) {
      throw AppFailure.validation(months.isEmpty ? 'Pick the months for a seasonal quest.' : 'Only seasonal quests have months.');
    }
    final before = db.areaQuests.get(quest.id);
    final saved = db.areaQuests.put(quest.copyWith(title: quest.title.trim(), meta: quest.meta.trim()));
    _audit(before == null ? 'area_quest.create' : 'area_quest.update', 'area_quests', saved.id, before: before?.toJson(), after: saved.toJson());
    return saved;
  });

  @override
  Future<AppResult<FaqArticle>> saveFaq(FaqArticle article) => tx(() {
    _admin();
    if (article.title.trim().isEmpty || article.bodyMd.trim().isEmpty) throw const AppFailure.validation('Add a title and an answer.');
    final before = db.faqArticles.get(article.id);
    final saved = article.copyWith(id: article.id.isEmpty ? Ids.uuid() : article.id, updatedAt: now);
    db.faqArticles.put(saved);
    _audit(before == null ? 'faq.create' : 'faq.update', 'faq_articles', saved.id);
    return saved;
  });

  @override
  Future<AppResult<LegalDocument>> publishLegal(LegalDocType type, String title, String bodyMd) => tx(() {
    _admin();
    if (bodyMd.trim().length < 50) throw const AppFailure.validation('The document looks too short.');
    final version = db.legalDocuments.where((d) => d.type == type).fold<int>(0, (a, d) => d.version > a ? d.version : a) + 1;
    final doc = LegalDocument(id: Ids.uuid(), type: type, version: version, title: title.trim(), bodyMd: bodyMd.trim(), publishedAt: now);
    db.legalDocuments.put(doc);
    _audit('legal.publish', 'legal_documents', doc.id, after: <String, dynamic>{'type': type.dbValue, 'version': version});
    return doc;
  });

  @override
  Stream<List<WeekendDropVm>> watchWeekendDrops() => watch(<String>{Tables.weekendDrops, Tables.notifications}, () {
    final rows = db.weekendDrops.all..sort((a, b) => b.sendAt.compareTo(a.sendAt));
    return <WeekendDropVm>[
      for (final d in rows)
        WeekendDropVm(
          drop: d,
          opened: () {
            final got = db.notifications.where((n) => n.type == NotificationType.deal && n.title == d.title && n.createdAt == d.sentAt);
            return d.sentAt == null || got.isEmpty ? null : got.where((n) => n.readAt != null).length;
          }(),
        ),
    ];
  });

  void _checkDraft(WeekendDropDraft d) {
    if (d.title.trim().isEmpty || d.body.trim().isEmpty) throw const AppFailure.validation('Add a title and message.');
    if (d.title.trim().length > 60) throw const AppFailure.validation('Keep the title under 60 characters.');
    if (d.body.trim().length > 180) throw const AppFailure.validation('Keep the message under 180 characters.');
  }

  @override
  Future<AppResult<int>> weekendDropReach(WeekendDropDraft d) =>
      run(() => fns.weekendDrops.audience(cityId: d.cityId, categoryIds: d.categoryIds, skipRecentBookers: d.skipRecentBookers).length, latency: false);

  @override
  Future<AppResult<WeekendDrop>> scheduleWeekendDrop(WeekendDropDraft d, DateTime sendAt) => tx(() {
    _admin();
    _checkDraft(d);
    if (WeekendDropRules.isQuiet(sendAt)) throw const AppFailure.validation('Pick a time between 9 am and 9 pm.');
    if (sendAt.isBefore(now.subtract(const Duration(minutes: 1)))) throw const AppFailure.validation('Pick a time in the future.');
    final drop = WeekendDrop(
      id: Ids.uuid(),
      cityId: d.cityId,
      title: d.title.trim(),
      body: d.body.trim(),
      deepLink: d.deepLink,
      categoryIds: d.categoryIds,
      skipRecentBookers: d.skipRecentBookers,
      sendAt: sendAt,
      createdBy: backend.meId,
      createdAt: now,
    );
    db.weekendDrops.put(drop);
    _audit('weekend_drop.schedule', 'weekend_drops', drop.id, after: <String, dynamic>{'title': drop.title, 'send_at': sendAt.toIso8601String()});
    return sendAt.isAfter(now) ? drop : drop.copyWith(recipients: fns.weekendDrops.send(drop), sentAt: now);
  });

  @override
  Future<AppResult<void>> cancelWeekendDrop(String dropId) => tx(() {
    _admin();
    final d = db.weekendDrops.require(dropId);
    if (d.sentAt != null) throw const AppFailure.conflict('This one has already gone out.');
    db.weekendDrops.remove(d.id);
    _audit('weekend_drop.cancel', 'weekend_drops', d.id, before: <String, dynamic>{'title': d.title});
  });

  @override
  Future<AppResult<void>> sendWeekendDropTest(WeekendDropDraft d) => tx(() {
    _admin();
    _checkDraft(d);
    fns.weekendDrops.notify(backend.meId, NotificationType.deal, 'Test: ${d.title.trim()}', d.body.trim(), d.deepLink);
  });

  // ------------------------------------------------------------ home and ranking

  @override
  Stream<HomeRankingVm> watchHomeRanking() =>
      watch(<String>{Tables.appConfig}, () => HomeRankingVm(weights: backend.rankingWeights, savedAt: db.appConfig.get('ranking_weights')?.updatedAt));

  @override
  Future<AppResult<void>> saveRankingWeights(RankingWeights w) => tx(() {
    _admin();
    if (w.toJson().values.any((v) => v < 0 || v > RankingWeights.max)) {
      throw const AppFailure.validation('Each weight is between 0 and 0.5.');
    }
    final before = backend.rankingWeights;
    db.appConfig.put(AppConfig(key: 'ranking_weights', value: w.toJson(), updatedAt: now));
    _audit('ranking.weights', 'app_config', 'ranking_weights', before: before.toJson(), after: w.toJson());
  });

  @override
  Future<AppResult<void>> setFeatureFlag(String key, bool enabled) => tx(() {
    _admin();
    final f = db.featureFlags.get(key);
    if (f == null) throw const AppFailure.notFound('That switch doesn’t exist.');
    db.featureFlags.put(f.copyWith(enabled: enabled));
    _audit(
      'flag.${enabled ? 'on' : 'off'}',
      'feature_flags',
      key,
      before: <String, dynamic>{'enabled': f.enabled},
      after: <String, dynamic>{'enabled': enabled},
    );
  });

  @override
  Future<AppResult<void>> excuseCancellation(String slotId, bool excused) => tx(() {
    _admin();
    final slot = db.slots.require(slotId);
    if (slot.cancelledAt == null) throw const AppFailure.validation('This session wasn’t cancelled.');
    db.slots.put(slot.copyWith(cancellationExcused: excused));
    _audit(excused ? 'cancellation.excuse' : 'cancellation.unexcuse', 'slots', slot.id);
  });

  @override
  Future<AppResult<Map<String, String>>> hostNames() => run(() {
    _admin();
    return <String, String>{for (final h in db.hosts.all) h.id: h.displayName};
  });

  @override
  Future<AppResult<AnalyticsVm>> analytics(AnalyticsQuery query) => run(() {
    _admin();
    final from = query.from;
    final to = query.to.isAfter(now.istDate) ? now.istDate : query.to;
    final days = to.difference(from).inDays + 1;
    final q = query.text.trim().toLowerCase();
    // Everything on the page is about these listings.
    final listings = <String, Experience>{
      for (final e in db.experiences.all)
        if ((query.cityId == null || e.cityId == query.cityId) &&
            (q.isEmpty || e.title.toLowerCase().contains(q) || (db.hosts.get(e.hostId)?.displayName ?? '').toLowerCase().contains(q)))
          e.id: e,
    };
    final all = db.bookings.where((b) => !b.createdAt.isAfter(now));
    // A customer is new on the day of their first paid booking anywhere.
    final first = <String, Booking>{};
    for (final b in all.where(_paid)) {
      final f = first[b.userId];
      if (f == null || b.createdAt.isBefore(f.createdAt)) first[b.userId] = b;
    }
    final mine = all.where((b) => listings.containsKey(b.experienceId)).toList();
    final slots = db.slots.where((s) => listings.containsKey(s.experienceId) && s.status != SlotStatus.cancelled && !s.startsAt.isAfter(now));
    final refunds = db.refunds.where((r) => r.status != RefundStatus.failed && listings.containsKey(db.bookings.get(r.bookingId)?.experienceId));

    AnalyticsTotals totals(DateTime a, DateTime z) {
      bool inside(DateTime at) => !at.istDate.isBefore(a) && !at.istDate.isAfter(z);
      final made = mine.where((b) => inside(b.createdAt)).toList();
      final paid = made.where(_paid).toList();
      final held = slots.where((s) => inside(s.startsAt));
      int sum(int Function(Booking b) f) => paid.fold<int>(0, (n, b) => n + f(b));
      return AnalyticsTotals(
        gmvPaise: sum((b) => b.totalPaise),
        bookings: paid.length,
        guests: sum((b) => b.guests),
        commissionPaise: sum((b) => b.earnedCommissionPaise),
        customers: paid.map((b) => b.userId).toSet().length,
        newCustomers: paid.where((b) => first[b.userId]?.id == b.id).length,
        cancelled: made.where((b) => b.status == BookingStatus.cancelledByUser || b.status == BookingStatus.cancelledByHost).length,
        refundedPaise: refunds.where((r) => inside(r.createdAt)).fold<int>(0, (n, r) => n + r.amountPaise),
        dealBookings: paid.where((b) => b.isDeal).length,
        promoPaise: sum((b) => b.promoFundedBy == FundedBy.platform ? b.promoDiscountPaise : 0),
        creditsPaise: sum((b) => b.creditsUsedPaise),
        linkBookings: paid.where((b) => b.viaHostLink).length,
        linkGivenUpPaise: sum(backend.commissionGivenUp),
        seats: held.fold<int>(0, (n, s) => n + s.capacity),
        seatsBooked: held.fold<int>(0, (n, s) => n + s.seatsBooked),
      );
    }

    bool inPeriod(Booking b) => !b.createdAt.istDate.isBefore(from) && !b.createdAt.istDate.isAfter(to);
    final paid = mine.where((b) => _paid(b) && inPeriod(b)).toList();
    final (:byMonth, :bucket, :starts) = _buckets(from, to);
    final points = <AnalyticsMetric, Map<DateTime, int>>{
      for (final m in AnalyticsMetric.values) m: <DateTime, int>{for (final d in starts) d: 0},
    };
    final weekdays = List<int>.filled(7, 0);
    final groups = <AnalyticsGroup, Map<String, List<Booking>>>{for (final g in AnalyticsGroup.values) g: <String, List<Booking>>{}};
    for (final b in paid) {
      final at = bucket(b.createdAt.istDate);
      void add(AnalyticsMetric m, int n) => points[m]![at] = points[m]![at]! + n;
      add(AnalyticsMetric.gmv, b.totalPaise);
      add(AnalyticsMetric.bookings, 1);
      add(AnalyticsMetric.guests, b.guests);
      add(AnalyticsMetric.commission, b.earnedCommissionPaise);
      if (first[b.userId]?.id == b.id) add(AnalyticsMetric.newCustomers, 1);
      weekdays[db.slots.require(b.slotId).startsAt.istDate.weekday - 1] += b.guests;
      final e = listings[b.experienceId]!;
      for (final (g, id) in <(AnalyticsGroup, String)>[
        (AnalyticsGroup.experience, e.id),
        (AnalyticsGroup.host, e.hostId),
        (AnalyticsGroup.category, e.categoryId),
        (AnalyticsGroup.city, e.cityId),
      ]) {
        (groups[g]![id] ??= <Booking>[]).add(b);
      }
    }
    String name(AnalyticsGroup g, String id) => switch (g) {
      AnalyticsGroup.experience => listings[id]!.title,
      AnalyticsGroup.host => db.hosts.get(id)?.displayName ?? 'Host removed',
      AnalyticsGroup.category => db.categories.require(id).name,
      AnalyticsGroup.city => db.cities.require(id).name,
    };
    final loss =
        mine
            .where(
              (b) =>
                  inPeriod(b) &&
                  (_paid(b) || b.status == BookingStatus.awaitingFriends) &&
                  (b.promoFundedBy == FundedBy.platform ? b.promoDiscountPaise : 0) + b.creditsUsedPaise > b.commissionPaise,
            )
            .map(_bookingVm)
            .toList()
          ..sort((a, b) => a.platformNetPaise.compareTo(b.platformNetPaise));
    final ist = now.ist;
    final monthStart = fromIst(ist.year, ist.month, 1);
    final overusing = <Experience>[];
    for (final e in listings.values) {
      final slots = db.slots.where((s) => s.experienceId == e.id && !s.startsAt.isBefore(monthStart));
      final dealSlots = slots.where((s) => db.slotDiscounts.where((d) => d.slotId == s.id).isNotEmpty).length;
      if (DealRules.isOverusing(slotsInMonth: slots.length, dealSlotsInMonth: dealSlots)) overusing.add(e);
    }
    final withListings = <String>{for (final e in db.experiences.all) e.cityId};
    return AnalyticsVm(
      cities: db.cities.where((x) => withListings.contains(x.id)).toList()..sort((x, y) => x.sortOrder.compareTo(y.sortOrder)),
      now: totals(from, to),
      before: totals(from.subtract(Duration(days: days)), from.subtract(const Duration(days: 1))),
      days: days,
      byMonth: byMonth,
      points: <AnalyticsMetric, List<KpiPoint>>{
        for (final m in points.entries) m.key: <KpiPoint>[for (final d in m.value.entries) KpiPoint(d.key, d.value)],
      },
      groups: <AnalyticsGroup, List<AnalyticsRow>>{
        for (final g in groups.entries)
          g.key: <AnalyticsRow>[
            for (final r in g.value.entries)
              AnalyticsRow(
                id: r.key,
                label: name(g.key, r.key),
                bookings: r.value.length,
                guests: r.value.fold<int>(0, (n, b) => n + b.guests),
                gmvPaise: r.value.fold<int>(0, (n, b) => n + b.totalPaise),
                commissionPaise: r.value.fold<int>(0, (n, b) => n + b.earnedCommissionPaise),
              ),
          ],
      },
      weekdays: weekdays,
      lossMaking: loss,
      overusingDeals: overusing,
    );
  });

  @override
  Stream<List<AuditVm>> watchAudit() => watch(<String>{Tables.adminAuditLog}, () {
    final rows = db.adminAuditLog.all..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return rows.map((e) => AuditVm(entry: e, adminName: backend.displayName(e.adminId))).toList();
  });
}

// ------------------------------------------------------------------- safety

class MockSafetyRepository extends MockRepo implements SafetyRepository {
  MockSafetyRepository(super.backend, super.fns);

  @override
  Stream<SosAlert?> watchOpenAlert() => watch(<String>{Tables.sosAlerts}, () {
    final id = backend.meIdOrNull;
    return id == null ? null : fns.sos.openFor(id);
  });

  @override
  Future<AppResult<SosAlert>> raiseSos({String? bookingId, DevicePosition? position, required Set<String> contactIds, required bool notifyTeam}) => run(
    () => fns.sos.raise(
      bookingId: bookingId,
      lat: position?.lat,
      lng: position?.lng,
      accuracyM: position?.accuracyM,
      contactIds: contactIds,
      notifyTeam: notifyTeam,
    ),
  );

  @override
  Future<AppResult<void>> updateSosLocation(String alertId, DevicePosition p) => run(() => fns.sos.updateLocation(alertId, p.lat, p.lng, p.accuracyM));

  @override
  Future<AppResult<void>> markSosSafe(String alertId) => run(() => fns.sos.markSafe(alertId));
}

/// The demo phone: walks slowly around the next trip's meeting point.
class MockLocationRepository extends MockRepo implements LocationRepository {
  MockLocationRepository(super.backend, super.fns);

  int _step = 0;

  @override
  Future<AppResult<DevicePosition>> current() => run(() {
    final id = backend.meIdOrNull;
    // On trip day the person is at the meeting point. Otherwise at home, in
    // Andheri West.
    final trips =
        db.bookings
            .where((b) => b.userId == id && b.status == BookingStatus.confirmed)
            .map((b) => (b, db.slots.require(b.slotId)))
            .where((t) => t.$2.endsAt.isAfter(now) && t.$2.startsAt.isBefore(now.add(const Duration(hours: 3))))
            .toList()
          ..sort((a, b) => a.$2.startsAt.compareTo(b.$2.startsAt));
    final e = trips.isEmpty ? null : db.experiences.require(trips.first.$1.experienceId);
    _step++;
    return DevicePosition(lat: (e?.meetingLat ?? 19.129) + 0.0004 + (_step % 10) * 0.00005, lng: (e?.meetingLng ?? 72.833) - 0.0003, accuracyM: 12);
  });
}
