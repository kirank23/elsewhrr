import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/states/not_found_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

void main() {
  late MockBackend b;
  late AppHarness h;

  Future<GoRouter> pumpApp(WidgetTester tester, {String? userId, bool hostMode = false}) async {
    h = await AppHarness.pump(tester, userId: userId, hostMode: hostMode);
    b = h.backend;
    return h.router;
  }

  Future<String> visit(WidgetTester tester, GoRouter router, String location) => h.visit(location);

  testWidgets('signed out: starts on Welcome, can browse, personal pages ask for sign-in', (tester) async {
    final router = await pumpApp(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, Routes.welcome);
    for (final l in <String>[
      Routes.explore,
      Routes.plan,
      Routes.passport,
      Routes.trips,
      Routes.search('koli'),
      Routes.seeAll('forYou'),
      Routes.seeAll('quest', questId: SeedIds.quest('monsoon-trail')),
      Routes.experience('koli-village-sunrise-walk'),
      Routes.experienceReviews('koli-village-sunrise-walk'),
      Routes.deals,
      Routes.mystery,
      Routes.quest(b.db.quests.all.first.id),
      Routes.help,
      Routes.faqArticle(b.db.faqArticles.all.first.id),
    ]) {
      expect(await visit(tester, router, l), l, reason: 'visitors can open $l');
    }
    for (final l in <String>[Routes.wishlist, Routes.profile, Routes.notifications, Routes.messages, Routes.squad, Routes.host, Routes.admin]) {
      final uri = Uri.parse(await visit(tester, router, l));
      expect(uri.path, Routes.login, reason: '$l needs an account');
      expect(uri.queryParameters['from'], l);
    }
    expect(await visit(tester, router, Routes.login), Routes.login);
    expect(await visit(tester, router, Routes.otp('9820012345')), startsWith(Routes.otpPath));
    expect(await visit(tester, router, Routes.demo), Routes.demo);
  });

  testWidgets('customer routes all render (Rohan)', (tester) async {
    final router = await pumpApp(tester, userId: SeedIds.rohan);
    final db = b.db;
    final booking = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan)!;
    final confirmed = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan && x.status == BookingStatus.completed)!;
    final onHold = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan && x.status == BookingStatus.awaitingFriends)!;
    final paid = db.payments.firstWhere((p) => p.bookingId == confirmed.id)!;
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
      Routes.seeAll('forYou'),
      Routes.seeAll('quest', questId: SeedIds.quest('monsoon-trail')),
      Routes.experience('koli-village-sunrise-walk'),
      Routes.experienceReviews('koli-village-sunrise-walk'),
      Routes.deals,
      Routes.mystery,
      Routes.wishlist,
      Routes.pickDate('koli-village-sunrise-walk'),
      Routes.pickDate('koli-village-sunrise-walk', slotId: slot.id),
      Routes.checkout(slot.id),
      Routes.checkout(slot.id, guests: 3),
      Routes.booking(booking.code),
      Routes.bookingConfirmed(confirmed.code),
      Routes.splitWaiting(onHold.code),
      Routes.changeDate(confirmed.code),
      Routes.bookingCancelled(confirmed.code),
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
      Routes.sos(confirmed.code),
      Routes.blockedPeople,
      Routes.report(ReportTarget.user, SeedIds.user('aditi')),
      Routes.demo,
    ];
    for (final l in locations) {
      expect(await visit(tester, router, l), l, reason: 'should stay on $l');
    }
    // Nothing to wait for on a confirmed booking, so it moves on.
    expect(await visit(tester, router, Routes.splitWaiting(confirmed.code)), Routes.bookingConfirmed(confirmed.code));
    // And a booking that isn't confirmed never shows the confirmation.
    expect(await visit(tester, router, Routes.bookingConfirmed(onHold.code)), Routes.splitWaiting(onHold.code));
    // A paid payment's page moves on too.
    expect(await visit(tester, router, Routes.payment(paid.gatewayOrderId)), isNot(startsWith('/payment')));
    // Customers can't open host or admin areas.
    expect(await visit(tester, router, Routes.admin), Routes.explore);
    expect(await visit(tester, router, Routes.host), Routes.hostApply);
    // Deep links.
    expect(await visit(tester, router, 'elsewhrr://experience/koli-village-sunrise-walk'), Routes.experience('koli-village-sunrise-walk'));
    expect(Routes.fromDeepLink('https://elsewhrr.com/pay/abc'), '/pay/abc');
    expect(await visit(tester, router, '/no/such/page'), '/no/such/page');
    expect(findHeadline('This trail goes nowhere'), findsWidgets);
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
      Routes.hostCalendar,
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
      Routes.adminWeekendDrop,
      Routes.adminPayments,
      Routes.adminRanking,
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
    expect(find.bySemanticsLabel('Elsewhrr admin'), findsOneWidget);
  });

  // Reads the routes from the router, so a new route can't be forgotten: an
  // unknown `:param` fails until it has a sample here.
  testWidgets('every route in the router opens a screen', (tester) async {
    Iterable<String> paths(List<RouteBase> routes, String parent) sync* {
      for (final r in routes) {
        final path = r is! GoRoute ? parent : (r.path.startsWith('/') ? r.path : '$parent/${r.path}');
        if (r is GoRoute && r.pageBuilder != null) yield path;
        yield* paths(r.routes, path);
      }
    }

    final router = await pumpApp(tester, userId: SeedIds.rohan);
    final db = b.db;
    final booking = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan)!;
    final host = db.hosts.firstWhere((x) => x.userId == SeedIds.ravi)!;
    final hosted = db.experiences.firstWhere((x) => x.hostId == host.id)!;
    final hostedSlot = db.slots.firstWhere((s) => s.experienceId == hosted.id)!;
    final share = db.paymentShares.firstWhere((s) => s.paymentLinkUrl != null)!;
    final samples = <String, String>{
      '/experience/:slug': 'koli-village-sunrise-walk',
      '/see-all/:rail': 'trending',
      '/checkout/:slotId': db.slots.all.firstWhere((s) => s.startsAt.isAfter(b.now)).id,
      '/booking/:code': booking.code,
      '/payment/:orderId': db.payments.firstWhere((p) => db.bookings.get(p.bookingId)?.userId == SeedIds.rohan)!.gatewayOrderId,
      '/pay/:token': Uri.parse(share.paymentLinkUrl!).pathSegments.last,
      '/quest/:questId': db.quests.all.first.id,
      '/celebration/:badgeId': db.badges.all.first.id,
      '/account/legal/:type': 'terms',
      '/help/article/:id': db.faqArticles.all.first.id,
      '/help/chat/:ticketId': db.supportTickets.firstWhere((t) => t.userId == SeedIds.rohan)!.id,
      '/friend/:username': 'aditi.rao',
      '/report/:target/:targetId': 'review/${db.reviews.firstWhere((r) => r.userId != SeedIds.rohan)!.id}',
      '/messages/:id': db.conversations.firstWhere((c) => c.userId == SeedIds.rohan && c.ticketId == null)!.id,
      '/host/listing/:id': hosted.id,
      '/host/session/:slotId': db.slots.firstWhere((s) => s.experienceId == hosted.id && s.startsAt.isAfter(b.now) && s.status == SlotStatus.open)!.id,
      '/host/check-in/:slotId': hostedSlot.id,
      '/host/messages/:id': db.conversations.firstWhere((c) => c.hostId == host.id)!.id,
      '/admin/listings/:id': db.listingReviews.all.first.id,
      '/admin/bookings/:id': db.bookings.all.first.id,
      '/admin/support/:id': db.supportTickets.all.first.id,
    };
    final all = paths(router.configuration.routes, '').toList();
    expect(all.length, greaterThan(80));
    for (final path in all) {
      var location = path;
      for (final s in samples.entries) {
        if (path == s.key || path.startsWith('${s.key}/')) location = path.replaceFirst(s.key, s.key.replaceFirst(RegExp(':.*'), s.value));
      }
      expect(location, isNot(contains(':')), reason: 'add a sample for $path');
      final user = path.startsWith('/admin')
          ? SeedIds.asha
          : path.startsWith('/host')
          ? SeedIds.ravi
          : SeedIds.rohan;
      if (b.session?.userId != user) await signIn(b, user, hostMode: user == SeedIds.ravi);
      await visit(tester, router, location);
      expect(find.byType(NotFoundScreen), findsNothing, reason: '$location has no screen');
      expect(find.byType(Scaffold), findsWidgets, reason: location);
    }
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
