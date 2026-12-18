import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/features/admin/admin_commission_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Milestone 6: host app and admin panel.

Host raviHost(MockBackend b) => b.db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;

List<Experience> raviExperiences(MockBackend b) {
  final h = raviHost(b);
  return b.db.experiences.where((e) => e.hostId == h.id).toList()..sort((a, c) => a.createdAt.compareTo(c.createdAt));
}

/// An upcoming slot of Ravi's with at least one booked (not checked-in) guest.
(Slot, BookingGuest) upcomingGuest(MockBackend b) {
  final mine = raviExperiences(b).map((e) => e.id).toSet();
  final now = b.clock.now();
  final slots = b.db.slots.where((s) => mine.contains(s.experienceId) && s.startsAt.isAfter(now) && s.status != SlotStatus.cancelled).toList()
    ..sort((a, c) => a.startsAt.compareTo(c.startsAt));
  for (final s in slots) {
    for (final bk in b.db.bookings.where((x) => x.slotId == s.id && x.status == BookingStatus.confirmed)) {
      final g = b.db.bookingGuests.firstWhere((g) => g.bookingId == bk.id && g.status == GuestStatus.booked);
      if (g != null) return (s, g);
    }
  }
  throw StateError('No upcoming guest for Ravi in seed');
}

List<String> hostLocations(MockBackend b) {
  final exps = raviExperiences(b);
  final (slot, _) = upcomingGuest(b);
  return <String>[
    Routes.host,
    Routes.hostCalendar,
    Routes.hostListings,
    Routes.hostEarnings,
    Routes.hostCommission,
    Routes.starHost,
    Routes.fillSeats,
    Routes.hostNextSteps,
    Routes.hostReviews,
    Routes.hostPayout,
    Routes.cancelSession(slot.id),
    Routes.newListing,
    for (var step = 1; step <= 4; step++) Routes.editListing(exps.first.id, step: step),
    Routes.calendar(exps.first.id),
    Routes.checkIn(slot.id),
  ];
}

List<String> adminLocations(MockBackend b) {
  final review = b.db.listingReviews.all.first;
  final booking = b.db.bookings.all.first;
  final ticket = b.db.supportTickets.all.first;
  return <String>[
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
}

void main() {
  const phone = Size(320, 640);
  const tablet = Size(1280, 800);

  Future<void> settle(WidgetTester tester, [int ms = 500]) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('Ravi (host mode): every host screen at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: phone, textScale: 1.3);
    for (final l in hostLocations(h.backend)) {
      await h.visit(l);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: l);
      expect(find.byType(ErrorState), findsNothing, reason: 'no error state on $l');
    }
  });

  testWidgets('Ravi on a tablet: host screens lay out wide', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: tablet);
    for (final l in hostLocations(h.backend)) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
  });

  testWidgets('Today shows earnings after commission and the next session', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 932));
    await h.visit(Routes.host);
    await settle(tester);
    expect(find.text('YOU EARNED IN DECEMBER'), findsOneWidget);
    expect(find.text('after fees and GST'), findsOneWidget);
    expect(find.text('NEXT UP'), findsOneWidget);
    await tapText(tester, 'Listings');
    expect(find.text('Koli village evening walk'), findsOneWidget);
  });

  testWidgets('Check-in: Simulate scan checks the next guest in', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 932));
    final (slot, guest) = upcomingGuest(h.backend);
    (h.backend.clock as FixedClock).advance(slot.startsAt.subtract(const Duration(minutes: 30)).difference(h.backend.clock.now()));
    await h.visit(Routes.checkIn(slot.id));
    await settle(tester);
    expect(find.text('Simulate scan'), findsOneWidget);
    await tapText(tester, 'Simulate scan');
    await settle(tester);
    final first = h.backend.db.bookingGuests
        .where((g) => h.backend.db.bookings.get(g.bookingId)?.slotId == slot.id && g.status == GuestStatus.checkedIn)
        .toList();
    expect(first, isNotEmpty);
    expect(find.textContaining('is checked in'), findsOneWidget);
    expect(guest.qrToken, isNotEmpty);
  });

  testWidgets('AI listing writer fills the title from rough notes', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 932));
    await h.visit(Routes.editListing(h.backend.db.experiences.firstWhere((e) => e.slug == 'worli-fort-heritage-walk')!.id));
    await settle(tester);
    expect(find.textContaining('STEP 2 OF 4'), findsOneWidget, reason: 'a draft opens where the host left off');
    await tester.enterText(
      find.byType(TextField).first,
      'Three hour sunrise walk through Worli Koliwada with fish market, tea with a Koli family and a boat ride.',
    );
    await tester.pump();
    await tapText(tester, 'Write it for me');
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    final titleField = tester.widgetList<TextField>(find.byType(TextField)).elementAt(1);
    expect(titleField.controller!.text, isNotEmpty);
  });

  testWidgets('Fill empty seats: preview shows earning per seat and publishes a deal', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 932));
    final before = h.backend.db.slotDiscounts.all.length;
    await h.visit(Routes.fillSeats);
    await settle(tester);
    final rows = find.byIcon(Icons.check_box_outline_blank_rounded);
    if (rows.evaluate().isEmpty) {
      expect(find.byType(EmptyState), findsOneWidget);
      return;
    }
    await tester.ensureVisible(rows.first);
    await tester.tap(rows.first);
    await settle(tester);
    final publish = find.textContaining('Start ');
    if (find.text('You earn per seat', skipOffstage: false).evaluate().isNotEmpty) {
      expect(publish, findsOneWidget);
      await tester.tap(publish);
      await settle(tester);
      expect(h.backend.db.slotDiscounts.all.length, before + 1);
    } else {
      expect(find.byIcon(Icons.error_outline_rounded, skipOffstage: false), findsWidgets);
    }
  });

  testWidgets('Kabir applies to host and sees next steps', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: const Size(430, 1400));
    await h.visit(Routes.hostApply);
    await settle(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Kabir Food Walks');
    final firstCategory = h.backend.db.categories.all.first.name;
    await tapText(tester, firstCategory);
    await tester.enterText(fields.at(1), 'I grew up in Mohammed Ali Road and have been taking friends on Ramzan food walks for years.');
    await tester.pump();
    await tapText(tester, 'Send application');
    await settle(tester);
    final app = h.backend.db.hostApplications.firstWhere((a) => a.userId == SeedIds.kabir);
    expect(app, isNotNull);
    expect(app!.status, HostApplicationStatus.submitted);
    expect(find.text('Kabir Food Walks'), findsOneWidget);
  });

  testWidgets('Asha (admin): every admin screen at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: phone, textScale: 1.3);
    for (final l in adminLocations(h.backend)) {
      await h.visit(l);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: l);
      expect(find.byType(ErrorState), findsNothing, reason: 'no error state on $l');
    }
  });

  testWidgets('Admin on a wide screen: sidebar and every screen', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: tablet);
    for (final l in adminLocations(h.backend)) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
      expect(find.bySemanticsLabel('Elsewhrr admin'), findsOneWidget, reason: 'sidebar on $l');
    }
  });

  testWidgets('Approving a listing makes it live and writes the audit log', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: tablet);
    final db = h.backend.db;
    final review = db.listingReviews.firstWhere((r) => r.status == ListingReviewStatus.pending)!;
    final auditBefore = db.adminAuditLog.all.length;
    await h.visit(Routes.adminListingReview(review.id));
    await settle(tester);
    await tapText(tester, 'Approve');
    await settle(tester);
    expect(db.listingReviews.get(review.id)!.status, ListingReviewStatus.approved);
    expect(db.experiences.get(review.experienceId)!.status, ExperienceStatus.live);
    expect(db.adminAuditLog.all.length, greaterThan(auditBefore));
    expect(db.adminAuditLog.all.any((a) => a.action == 'listing.approved' && a.targetId == review.id), isTrue);
  });

  testWidgets('Commission check-a-booking shows the locked rate', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: tablet);
    final booking = h.backend.db.bookings.firstWhere((b) => b.status == BookingStatus.confirmed)!;
    await h.visit(Routes.adminCommission);
    await settle(tester);
    expect(find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Schedule a rate change'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, booking.code);
    await tapText(tester, 'Check');
    await settle(tester);
    expect(find.textContaining(booking.code), findsWidgets);
    expect(find.textContaining('${AdminCommissionScreen.scopeLabel(booking.commissionRule)} v'), findsOneWidget);
  });

  testWidgets('Priya (support only): commission and payouts are read-only', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.priya, size: tablet);
    await h.visit(Routes.adminCommission);
    await settle(tester);
    expect(find.textContaining('Read-only'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Schedule a rate change'), findsNothing);
    await h.visit(Routes.adminPayouts);
    await settle(tester);
    expect(find.textContaining('Read-only: approving payouts'), findsOneWidget);
  });

  testWidgets('Support: agent reply lands in the ticket and is audited', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.priya, size: const Size(430, 932));
    final db = h.backend.db;
    final ticket = db.supportTickets.firstWhere((t) => t.status != TicketStatus.resolved)!;
    await h.visit(Routes.adminTicket(ticket.id));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Hi, Priya here. Looking into it now.');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settle(tester);
    final conv = db.conversations.firstWhere((c) => c.ticketId == ticket.id)!;
    expect(db.messages.where((m) => m.conversationId == conv.id && m.senderType == MessageSenderType.agent && m.body.startsWith('Hi, Priya')), isNotEmpty);
    expect(db.adminAuditLog.all.any((a) => a.action == 'support.reply' && a.targetId == ticket.id), isTrue);
  });
}
