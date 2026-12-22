import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/ids.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/features/demo/demo_controls_screen.dart';
import 'package:elsewhrr/l10n/app_localizations_hi.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Milestone 4 screens: account, help, social, messages and reviews.
List<String> accountLocations(MockBackend b) {
  final db = b.db;
  final rohan = SeedIds.rohan;
  final ticket = db.supportTickets.firstWhere((t) => t.userId == rohan);
  final convo = db.conversations.firstWhere((c) => c.userId == rohan && c.ticketId == null);
  final friend = db.profiles.firstWhere(
    (p) => p.id != rohan && db.friendships.all.any((f) => (f.userA == rohan && f.userB == p.id) || (f.userB == rohan && f.userA == p.id)),
  );
  final reviewed = db.reviews.firstWhere((r) => r.userId == rohan);
  final unreviewed = db.bookings.firstWhere(
    (x) => x.userId == rohan && x.status == BookingStatus.completed && db.reviews.firstWhere((r) => r.bookingId == x.id) == null,
  );
  return <String>[
    Routes.profile,
    Routes.editProfile,
    Routes.accountSettings,
    Routes.privacy,
    Routes.language,
    Routes.currency,
    Routes.deleteAccount,
    Routes.legal,
    for (final t in LegalDocType.values) Routes.legalDocument(t.dbValue),
    Routes.legalDocument('nonsense'),
    Routes.emergencyContacts,
    Routes.help,
    Routes.faqArticle(Ids.seed('faq:0')),
    Routes.faqArticle(Ids.seed('faq:7')),
    if (ticket != null) Routes.supportChat(ticket.id),
    Routes.supportChat('missing-ticket'),
    Routes.notifications,
    Routes.friends(),
    Routes.friends(tab: 'requests'),
    Routes.addFriends,
    Routes.invite,
    Routes.squad,
    if (friend != null) Routes.friend(friend.username),
    Routes.messages,
    if (convo != null) Routes.thread(convo.id),
    Routes.myReviews,
    Routes.experienceReviews('koli-village-sunrise-walk'),
    if (unreviewed != null) Routes.writeReview(unreviewed.code),
    if (reviewed != null) Routes.writeReview(db.bookings.require(reviewed.bookingId).code),
  ];
}

void main() {
  const phone = Size(320, 640);

  Future<void> settle(WidgetTester tester, [int ms = 500]) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  testWidgets('Rohan: every account/help/social screen at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    for (final l in accountLocations(h.backend)) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: 'no error state on $l');
    }
  });

  testWidgets('Rohan on a tablet: messages two-pane, reviews, help', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(1024, 768));
    for (final l in <String>[Routes.messages, Routes.profile, Routes.help, Routes.experienceReviews('koli-village-sunrise-walk'), Routes.squad]) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
  });

  testWidgets('Ravi in host mode: profile and guest messages', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: phone, textScale: 1.3);
    final host = h.backend.db.hosts.firstWhere((x) => x.userId == SeedIds.ravi)!;
    final convo = h.backend.db.conversations.firstWhere((c) => c.hostId == host.id && c.ticketId == null);
    for (final l in <String>[Routes.hostProfile, Routes.hostMessages, if (convo != null) Routes.hostThread(convo.id)]) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
    if (convo != null) {
      await tester.enterText(find.byType(TextField).last, 'Call me on 98200 12345');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await settle(tester);
      final sent = h.backend.db.messages.where((m) => m.conversationId == convo.id && m.body.contains('98200')).single;
      expect(sent.isFlagged, isTrue);
      expect(find.textContaining('Phone number shared'), findsWidgets);
    }
  });

  testWidgets('Kabir (new user): empty states on social screens', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: phone, textScale: 1.3);
    await h.visit(Routes.friends());
    expect(findHeadline('No friends yet'), findsOneWidget);
    await h.visit(Routes.messages);
    expect(findHeadline('No messages yet'), findsOneWidget);
    await h.visit(Routes.myReviews);
    expect(findHeadline('All caught up'), findsOneWidget);
    await h.visit(Routes.emergencyContacts);
    expect(find.text('No contacts yet'), findsOneWidget);
    await h.visit(Routes.invite);
    await h.visit(Routes.addFriends);
    expect(find.byType(ErrorState), findsNothing);
  });

  testWidgets('Hindi can’t be picked until it covers the whole app; anyone on it sees English', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final db = h.backend.db;
    db.profiles.put(db.profiles.require(SeedIds.rohan).copyWith(languageCode: 'hi'));
    db.notify(<String>{Tables.profiles});
    await h.visit(Routes.language);
    expect(find.text('Hindi · Coming soon'), findsOneWidget);
    await tester.tap(find.text('हिन्दी'));
    await settle(tester);
    await h.visit(Routes.profile);
    expect(find.text('प्रोफ़ाइल'), findsNothing);
    expect(find.text('Profile'), findsWidgets);
    expect(AppLocalizationsHi().appName, 'Elsewhrr');
    // The saved choice is kept for when Hindi is ready.
    expect(db.profiles.require(SeedIds.rohan).languageCode, 'hi');
  });

  testWidgets('Triple long-press on the app version opens demo controls', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.profile);
    final version = find.textContaining('1.0.0');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
    await settle(tester);
    for (var i = 0; i < 3; i++) {
      await tester.longPress(version);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    expect(find.byType(DemoControlsScreen), findsOneWidget);
  });

  testWidgets('Support chat: assistant replies, then Priya takes over', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.help);
    await tester.tap(find.text('Chat with us'));
    await settle(tester);
    expect(find.widgetWithText(TopBar, 'Elsewhrr assistant'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'How do refunds work?');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.widgetWithText(ChatBubble, 'How do refunds work?'), findsOneWidget);
    expect(find.textContaining('is typing'), findsOneWidget);
    await settle(tester, 1000);
    expect(find.textContaining('is typing'), findsNothing);

    await tester.tap(find.text('Talk to a person'));
    await settle(tester, 1500);
    await settle(tester, 1500);
    expect(find.text('Priya · Support'), findsOneWidget);
    expect(find.textContaining('I’m Priya'), findsOneWidget);
  });

  testWidgets('Accepting a friend request moves them to Friends', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    final db = h.backend.db;
    final before = db.friendships.all.length;
    await h.visit(Routes.friends(tab: 'requests'));
    await tester.tap(find.text('Accept').first);
    await settle(tester);
    expect(db.friendships.all.length, before + 1);
    expect(find.textContaining('are now friends'), findsOneWidget);
  });

  testWidgets('Emergency contacts stop at three', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: const Size(430, 932));
    await h.visit(Routes.emergencyContacts);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Add a contact'));
      await settle(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Contact ${'ABC'[i]}');
      await tester.enterText(fields.at(1), '98200 1000$i');
      await tester.tap(find.text('Add contact'));
      await settle(tester);
    }
    expect(h.backend.db.emergencyContacts.where((c) => c.userId == SeedIds.kabir).length, 3);
    expect(find.textContaining('You’ve added 3 contacts'), findsOneWidget);
  });

  testWidgets('Delete account: OTP schedules deletion with 14-day grace, then cancel', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: const Size(430, 932));
    await h.visit(Routes.deleteAccount);
    await tester.scrollUntilVisible(find.text('Send code and delete'), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Send code and delete'));
    await tester.pump();
    await tester.tap(find.text('Send code and delete'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '123456');
    await settle(tester);
    final req = h.backend.db.deletionRequests.firstWhere((d) => d.userId == SeedIds.kabir);
    expect(req, isNotNull);
    expect(req!.scheduledFor.difference(h.backend.now).inDays, 14);
    expect(find.text('Keep my account'), findsOneWidget);
    await tester.tap(find.text('Keep my account'));
    await settle(tester);
    expect(h.backend.db.deletionRequests.require(req.id).status, DeletionStatus.cancelled);
  });

  testWidgets('Display currency shows an estimate but charges stay in INR', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(430, 932));
    await h.visit(Routes.currency);
    expect(find.textContaining('charged in INR'), findsOneWidget);
    await tester.tap(find.textContaining('USD ·'));
    await settle(tester);
    expect(h.backend.db.profiles.require(SeedIds.rohan).displayCurrency, 'USD');
    await h.visit(Routes.experience('koli-village-sunrise-walk'));
    await settle(tester);
    expect(find.textContaining(r'≈ US$'), findsWidgets);
  });
}
