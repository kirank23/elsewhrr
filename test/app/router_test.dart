import 'package:experiences/app/routes.dart';
import 'package:experiences/data/mock/mock_backend.dart';
import 'package:experiences/data/mock/mock_database.dart';
import 'package:experiences/data/mock/seed/seed_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';

void main() {
  late MockBackend b;
  late AppHarness h;

  Future<GoRouter> pumpApp(WidgetTester tester, {String? userId, bool hostMode = false}) async {
    h = await AppHarness.pump(tester, userId: userId, hostMode: hostMode);
    b = h.backend;
    return h.router;
  }

  Future<String> visit(WidgetTester tester, GoRouter router, String location) => h.visit(location);

  testWidgets('signed out: protected routes go to welcome', (tester) async {
    final router = await pumpApp(tester);
    expect(await visit(tester, router, Routes.trips), Routes.welcome);
    expect(await visit(tester, router, Routes.login), Routes.login);
    expect(await visit(tester, router, Routes.otp('9820012345')), startsWith(Routes.otpPath));
    expect(await visit(tester, router, Routes.demo), Routes.demo);
  });

  testWidgets('customer routes all render (Rohan)', (tester) async {
    final router = await pumpApp(tester, userId: SeedIds.rohan);
    final db = b.db;
    final booking = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan)!;
    final share = db.paymentShares.firstWhere((s) => s.paymentLinkUrl != null)!;
    final ticket = db.supportTickets.firstWhere((t) => t.userId == SeedIds.rohan)!;
    final convo = db.conversations.firstWhere((c) => c.userId == SeedIds.rohan && c.ticketId == null)!;
    final quest = db.quests.all.first;
    final badge = db.badges.all.first;
    final faq = db.faqArticles.all.first;
    final slot = db.slots.all.firstWhere((s) => s.startsAt.isAfter(b.now));
    final locations = <String>[
      Routes.explore,
      Routes.plan,
      Routes.passport,
      Routes.trips,
      Routes.search('koli'),
      Routes.experience('koli-village-sunrise-walk'),
      Routes.experienceReviews('koli-village-sunrise-walk'),
      Routes.deals,
      Routes.mystery,
      Routes.wishlist,
      Routes.checkout(slot.id),
      Routes.booking(booking.code),
      Routes.bookingConfirmed(booking.code),
      Routes.tripDay(booking.code),
      Routes.writeReview(booking.code),
      Routes.trivia(booking.code),
      Routes.pay(Uri.parse(share.paymentLinkUrl!).pathSegments.last),
      Routes.quest(quest.id),
      Routes.celebration(badge.id),
      Routes.levels,
      Routes.neighbourhoodMap,
      Routes.guessThePlace,
      Routes.storyCards,
      Routes.profile,
      Routes.editProfile,
      Routes.accountSettings,
      Routes.privacy,
      Routes.language,
      Routes.currency,
      Routes.deleteAccount,
      Routes.legal,
      Routes.legalDocument('terms'),
      Routes.emergencyContacts,
      Routes.paymentMethods,
      Routes.promoCodes,
      Routes.credits,
      Routes.payments,
      Routes.myReviews,
      Routes.help,
      Routes.faqArticle(faq.id),
      Routes.supportChat(ticket.id),
      Routes.notifications,
      Routes.friends(),
      Routes.friends(tab: 'requests'),
      Routes.addFriends,
      Routes.invite,
      Routes.squad,
      Routes.friend('aditi.rao'),
      Routes.messages,
      Routes.thread(convo.id),
      Routes.demo,
    ];
    for (final l in locations) {
      expect(await visit(tester, router, l), l, reason: 'should stay on $l');
    }
    // A confirmed booking's pending page moves on to the confirmation.
    expect(await visit(tester, router, Routes.paymentPending(booking.code)), Routes.bookingConfirmed(booking.code));
    // Customers can't open host or admin areas.
    expect(await visit(tester, router, Routes.admin), Routes.explore);
    expect(await visit(tester, router, Routes.host), Routes.hostApply);
    // Deep links.
    expect(await visit(tester, router, 'wanderture://experience/koli-village-sunrise-walk'), Routes.experience('koli-village-sunrise-walk'));
    expect(Routes.fromDeepLink('https://wanderture.in/pay/abc'), '/pay/abc');
    expect(await visit(tester, router, '/no/such/page'), '/no/such/page');
    expect(find.text('This trail goes nowhere'), findsWidgets);
  });

  testWidgets('host routes all render (Ravi)', (tester) async {
    final router = await pumpApp(tester, userId: SeedIds.ravi, hostMode: true);
    final db = b.db;
    final host = db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;
    final e = db.experiences.firstWhere((x) => x.hostId == host.id)!;
    final slot = db.slots.firstWhere((s) => s.experienceId == e.id)!;
    final convo = db.conversations.firstWhere((c) => c.hostId == host.id)!;
    for (final l in <String>[
      Routes.host,
      Routes.hostListings,
      Routes.hostEarnings,
      Routes.hostProfile,
      Routes.hostApply,
      Routes.hostNextSteps,
      Routes.newListing,
      Routes.editListing(e.id),
      Routes.calendar(e.id),
      Routes.fillSeats,
      Routes.checkIn(slot.id),
      Routes.hostCommission,
      Routes.hostMessages,
      Routes.hostThread(convo.id),
      Routes.starHost,
    ]) {
      expect(await visit(tester, router, l), l);
    }
  });

  testWidgets('admin routes all render (Asha), narrow and wide', (tester) async {
    final router = await pumpApp(tester, userId: SeedIds.asha);
    final db = b.db;
    final review = db.listingReviews.all.first;
    final booking = db.bookings.all.first;
    final ticket = db.supportTickets.all.first;
    final routes = <String>[
      Routes.admin,
      Routes.adminListings,
      Routes.adminListingReview(review.id),
      Routes.adminApplications,
      Routes.adminQuests,
      Routes.adminBookings,
      Routes.adminBooking(booking.id),
      Routes.adminPayouts,
      Routes.adminCommission,
      Routes.adminPromos,
      Routes.adminSupport,
      Routes.adminTicket(ticket.id),
      Routes.adminContent,
      Routes.adminBroadcast,
      Routes.adminAnalytics,
      Routes.adminAudit,
    ];
    for (final l in routes) {
      expect(await visit(tester, router, l), l);
    }
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();
    for (final l in routes.take(3)) {
      expect(await visit(tester, router, l), l);
    }
    expect(find.text('Wanderture admin'), findsOneWidget);
  });

  testWidgets('maintenance and force update take over', (tester) async {
    final router = await pumpApp(tester, userId: SeedIds.rohan);
    b.fault.update(b.fault.settings.copyWith(maintenance: true));
    await tester.pump();
    expect(await visit(tester, router, Routes.trips), Routes.maintenance);
    expect(await visit(tester, router, Routes.demo), Routes.demo);
    b.fault.update(b.fault.settings.copyWith(maintenance: false, forceUpdate: true));
    expect(await visit(tester, router, Routes.trips), Routes.forceUpdate);
    b.fault.update(b.fault.settings.copyWith(forceUpdate: false));
    expect(await visit(tester, router, Routes.forceUpdate), Routes.explore);
  });
}
