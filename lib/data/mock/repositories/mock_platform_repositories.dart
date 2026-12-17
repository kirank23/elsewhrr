import 'dart:async';
import 'dart:convert';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../domain/deals/deal_rules.dart';
import '../../../domain/hosts/onboarding_steps.dart';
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
      'badges': <Object>[for (final b in db.userBadges.where((b) => b.userId == me)) b.toJson()],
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
      badges: db.userBadges.where((b) => b.userId == me).length,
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
    // 30 whole IST days including today, so the totals match the daily charts.
    final ist = now.ist;
    final today = fromIst(ist.year, ist.month, ist.day);
    final from = today.subtract(const Duration(days: 29));
    final recent = db.bookings.where((b) => _paid(b) && !b.createdAt.isBefore(from) && !b.createdAt.isAfter(now)).toList();
    final gmv = recent.fold<int>(0, (a, b) => a + b.totalPaise);
    final commission = recent.fold<int>(0, (a, b) => a + b.commissionPaise);
    final gmvDaily = <KpiPoint>[];
    final countDaily = <KpiPoint>[];
    for (int i = 29; i >= 0; i--) {
      final d0 = today.subtract(Duration(days: i));
      final d1 = d0.add(const Duration(days: 1));
      final day = recent.where((b) => !b.createdAt.isBefore(d0) && b.createdAt.isBefore(d1));
      gmvDaily.add(KpiPoint(d0, day.fold<int>(0, (a, b) => a + b.totalPaise)));
      countDaily.add(KpiPoint(d0, day.length));
    }
    final hostsWithSlots = db.experiences.where((e) => e.status == ExperienceStatus.live || e.status == ExperienceStatus.inReview).map((e) => e.hostId).toSet();
    final base = recent.fold<int>(0, (a, b) => a + b.commissionBasePaise);
    return AdminOverviewVm(
      gmv30dPaise: gmv,
      bookings30d: recent.length,
      commission30dPaise: commission,
      takeRateBps: base == 0 ? 0 : (commission * 10000 ~/ base),
      activeHosts: hostsWithSlots.length,
      pendingReviews: db.listingReviews.where((r) => r.status == ListingReviewStatus.pending).length,
      pendingApplications: db.hostApplications
          .where((a) => a.status == HostApplicationStatus.submitted || a.status == HostApplicationStatus.trialScheduled)
          .length,
      openSafetyTickets: db.supportTickets.where((t) => t.priority == TicketPriority.safety && t.status != TicketStatus.resolved).length,
      gmvDaily: gmvDaily,
      bookingsDaily: countDaily,
    );
  });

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
        'You’re a Elsewhrr host!',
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
    refunds: db.refunds.where((r) => r.bookingId == b.id),
    payments: db.payments.where((p) => p.bookingId == b.id),
  );

  @override
  Future<AppResult<List<AdminBookingVm>>> searchBookings(String query) => run(() {
    _admin();
    final q = query.trim().toLowerCase();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final rows = db.bookings.where((b) {
      if (q.isEmpty) return true;
      if (b.code.toLowerCase().contains(q)) return true;
      final p = db.profiles.get(b.userId);
      if (p == null) return false;
      if (p.fullName.toLowerCase().contains(q) || p.username.toLowerCase().contains(q)) return true;
      return digits.length >= 4 && (p.phoneE164 ?? '').contains(digits);
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return rows.take(50).map(_bookingVm).toList();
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
  Stream<List<AdminPayoutVm>> watchPayouts(PayoutStatus status) => watch(<String>{Tables.payouts}, () {
    final rows = db.payouts.where((p) => p.status == status)..sort((a, b) => a.releaseAt.compareTo(b.releaseAt));
    return rows.map((p) {
      final b = db.bookings.require(p.bookingId);
      return AdminPayoutVm(
        payout: p,
        hostName: db.hosts.get(p.hostId)?.displayName ?? '',
        bookingCode: b.code,
        experienceTitle: db.experiences.get(b.experienceId)?.title ?? '',
      );
    }).toList();
  });

  @override
  Future<AppResult<int>> releasePayouts(List<String> payoutIds) => tx(() {
    _admin(finance: true);
    if (payoutIds.isEmpty) throw const AppFailure.validation('Pick at least one payout.');
    final n = fns.releasePayouts(payoutIds: payoutIds);
    _audit('payouts.release', 'payouts', payoutIds.join(','), after: <String, dynamic>{'count': n});
    return n;
  });

  @override
  Stream<List<PromoStatsVm>> watchPromos() => watch(<String>{Tables.promoCodes, Tables.promoRedemptions}, () {
    final rows = db.promoCodes.all..sort((a, b) => b.endsAt.compareTo(a.endsAt));
    return rows.map((p) {
      final reds = db.promoRedemptions.where((r) => r.promoCodeId == p.id);
      return PromoStatsVm(promo: p, redemptions: reds.length, discountGivenPaise: reds.fold<int>(0, (a, r) => a + r.discountPaise));
    }).toList();
  });

  @override
  Future<AppResult<PromoCode>> savePromo(PromoCode promo) => tx(() {
    _admin();
    final code = promo.code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{4,16}$').hasMatch(code)) throw const AppFailure.validation('Codes are 4–16 letters or numbers.');
    if (db.promoCodes.firstWhere((p) => p.code == code && p.id != promo.id) != null) throw const AppFailure.conflict('That code already exists.');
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
  Future<AppResult<Quest>> createQuest({
    required String name,
    required String cityId,
    required String description,
    required DateTime startsAt,
    required DateTime endsAt,
    required List<String> experienceIds,
    required QuestRule rule,
    required int requiredCount,
    required BadgeCategory badgeCategory,
    required BadgeTier badgeTier,
    String? rewardPromoId,
    required int xpReward,
  }) => tx(() {
    _admin();
    if (name.trim().length < 3) throw const AppFailure.validation('Name the quest.');
    if (experienceIds.length < 2) throw const AppFailure.validation('Pick at least 2 experiences.');
    if (!endsAt.isAfter(startsAt)) throw const AppFailure.validation('The end date must be after the start.');
    if (rule == QuestRule.anyN && (requiredCount < 1 || requiredCount > experienceIds.length)) {
      throw AppFailure.validation('Required count must be between 1 and ${experienceIds.length}.');
    }
    final slug = name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final badge = AppBadge(
      id: Ids.uuid(),
      slug: '$slug-${Ids.token(4).toLowerCase()}',
      name: name.trim(),
      category: badgeCategory,
      tier: badgeTier,
      cityId: cityId,
      description: 'Complete the ${name.trim()} quest.',
    );
    db.badges.put(badge);
    final q = Quest(
      id: Ids.uuid(),
      name: name.trim(),
      cityId: cityId,
      description: description.trim(),
      rule: rule,
      requiredCount: rule == QuestRule.all ? experienceIds.length : requiredCount,
      badgeId: badge.id,
      rewardPromoId: rewardPromoId,
      xpReward: xpReward,
      startsAt: startsAt,
      endsAt: endsAt,
    );
    db.quests.put(q);
    for (int i = 0; i < experienceIds.length; i++) {
      db.questItems.put(QuestItem(questId: q.id, experienceId: experienceIds[i], sortOrder: i));
    }
    _audit('quest.create', 'quests', q.id, after: q.toJson());
    return q;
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
  Future<AppResult<int>> broadcast({required String cityId, required String title, required String body, required String deepLink}) => tx(() {
    _admin();
    if (title.trim().isEmpty || body.trim().isEmpty) throw const AppFailure.validation('Add a title and message.');
    final users = db.profiles.where((p) => p.homeCityId == cityId && !p.isDeleted && p.fullName.isNotEmpty);
    for (final u in users) {
      final prefs = db.notificationPreferences.get(u.id);
      if (prefs != null && !prefs.deals) continue;
      fns.createDeal.notify(u.id, NotificationType.deal, title.trim(), body.trim(), deepLink);
    }
    _audit('broadcast.send', 'cities', cityId, after: <String, dynamic>{'title': title.trim(), 'recipients': users.length});
    return users.length;
  });

  @override
  Future<AppResult<Map<String, String>>> hostNames() => run(() {
    _admin();
    return <String, String>{for (final h in db.hosts.all) h.id: h.displayName};
  });

  @override
  Future<AppResult<AnalyticsVm>> analytics() => run(() {
    _admin();
    final paid = db.bookings.where(_paid);
    final committed = db.bookings.where((b) => _paid(b) || b.status == BookingStatus.awaitingFriends);
    final loss =
        committed
            .where((b) => (b.promoFundedBy == FundedBy.platform ? b.promoDiscountPaise : 0) + b.creditsUsedPaise > b.commissionPaise)
            .map(_bookingVm)
            .toList()
          ..sort((a, b) => a.platformNetPaise.compareTo(b.platformNetPaise));
    final deals = paid.where((b) => b.isDeal).length;
    final from = now.subtract(const Duration(days: 30));
    final byExp = <String, (int, int)>{};
    for (final b in paid.where((b) => b.createdAt.isAfter(from))) {
      final cur = byExp[b.experienceId] ?? (0, 0);
      byExp[b.experienceId] = (cur.$1 + 1, cur.$2 + b.totalPaise);
    }
    final top = byExp.entries.map((e) => (db.experiences.require(e.key), e.value.$1, e.value.$2)).toList()..sort((a, b) => b.$3.compareTo(a.$3));
    final ist = now.ist;
    final monthStart = fromIst(ist.year, ist.month, 1);
    final overusing = <Experience>[];
    for (final e in db.experiences.all) {
      final slots = db.slots.where((s) => s.experienceId == e.id && !s.startsAt.isBefore(monthStart));
      final dealSlots = slots.where((s) => db.slotDiscounts.where((d) => d.slotId == s.id).isNotEmpty).length;
      if (DealRules.isOverusing(slotsInMonth: slots.length, dealSlotsInMonth: dealSlots)) overusing.add(e);
    }
    return AnalyticsVm(
      lossMaking: loss,
      dealBookings: deals,
      dealSharePct: paid.isEmpty ? 0 : deals * 100 ~/ paid.length,
      topExperiences: top.take(10).toList(),
      overusingDeals: overusing,
    );
  });

  @override
  Stream<List<AuditVm>> watchAudit() => watch(<String>{Tables.adminAuditLog}, () {
    final rows = db.adminAuditLog.all..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return rows.take(200).map((e) => AuditVm(entry: e, adminName: backend.displayName(e.adminId))).toList();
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
