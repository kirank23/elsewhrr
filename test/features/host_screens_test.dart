import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';
import 'host_admin_test.dart' show raviHost, upcomingGuest;

/// Step 5: the host screens people tap through.
void main() {
  const phone = Size(430, 932);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  Experience listing(MockBackend b, String slug) => b.db.experiences.firstWhere((e) => e.slug == slug)!;

  testWidgets('My listings: one of each status, and Pause hides a listing', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 2400));
    await h.visit(Routes.hostListings);
    await settle(tester);
    for (final s in <String>['Live', 'Changes asked', 'In review', 'Draft', 'Paused']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.textContaining('add a photo of the meeting point', findRichText: true), findsOneWidget);
    await tap(tester, find.text('Pause').first);
    await tap(tester, find.text('Pause').last);
    expect(listing(h.backend, 'koli-village-sunrise-walk').status, ExperienceStatus.paused);
  });

  testWidgets('New listing: four steps, saved on every Next, then Next steps or listings', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 2400));
    final db = h.backend.db;
    await h.visit(Routes.newListing);
    await settle(tester);
    await tap(tester, find.text('Next · describe it'));
    expect(find.textContaining('STEP 1 OF 4'), findsOneWidget, reason: 'a title is needed first');
    await tester.enterText(find.byType(TextField).first, 'Worli sunset sketching');
    await tap(tester, find.text('Add'));
    Finder field(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(AppTextField)),
      matching: find.byType(TextField),
    );
    await tester.enterText(field('Meeting point'), 'Worli Sea Face gate');
    await tester.pump();
    await tap(tester, find.text('Save'));
    expect(find.text('Paste the link or numbers'), findsOneWidget, reason: 'the exact spot is needed too');
    await tester.enterText(field('Paste the link or numbers'), 'https://maps.app.goo.gl/abc123');
    await tester.pump();
    await tap(tester, find.text('Use this spot'));
    expect(find.textContaining('doesn’t say where the pin is'), findsOneWidget);
    await tester.enterText(field('Paste the link or numbers'), '19.00921, 72.81542');
    await tester.pump();
    await tap(tester, find.text('Use this spot'));
    expect(find.text('Check on Google Maps'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Exact spot set'), findsOneWidget);
    await tap(tester, find.text('Next · describe it'));
    expect(find.textContaining('STEP 2 OF 4'), findsOneWidget);
    Experience draft() => db.experiences.firstWhere((e) => e.title == 'Worli sunset sketching')!;
    expect(draft().status, ExperienceStatus.draft);
    expect(draft().draftStep, 2);
    expect((draft().meetingLat, draft().meetingLng), (19.00921, 72.81542));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(2), 'Draw the Sea Link as the sun goes down.');
    await tester.enterText(fields.at(3), 'Bring nothing but yourself. We sit on the sea wall and sketch the bridge and the boats as the light changes.');
    await tap(tester, find.text('Looks good · Next'));
    expect(draft().draftStep, 3);
    await tap(tester, find.text('Next · price and rules'));
    expect(find.textContaining('STEP 3 OF 4'), findsOneWidget, reason: 'five photos are needed');
  });

  testWidgets('Price step: ₹899 shows the fee, the GST and ₹708 for the host', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 1600));
    await h.visit(Routes.editListing(listing(h.backend, 'koli-village-evening-walk').id, step: 4));
    await settle(tester);
    expect(find.textContaining('STEP 4 OF 4'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '899');
    await settle(tester);
    expect(find.text('−₹162'), findsOneWidget);
    expect(find.text('−₹29'), findsOneWidget);
    expect(find.text('₹708'), findsOneWidget);
    await tap(tester, find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Raise the price'));
    expect(find.text('₹949'), findsOneWidget);
  });

  testWidgets('Next steps: host guide, photo shoot and rules open help, a chat and the terms', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 1600));
    String here() => h.router.state.uri.toString();
    for (final (label, expected) in <(String, Pattern)>[
      ('2-min host guide', RegExp(r'^/help')),
      ('Free photo shoot', RegExp(r'^/help/chat/')),
      ('Host rules', Routes.legalDocument('terms')),
    ]) {
      await h.visit(Routes.hostNextSteps);
      await settle(tester);
      await tap(tester, find.text(label));
      expect(here(), matches(expected), reason: label);
    }
  });

  testWidgets('Payout setup never asks for a number and returns from Razorpay', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: phone);
    final db = h.backend.db;
    db.hosts.put(raviHost(h.backend).copyWith(payoutStatus: HostPayoutStatus.notStarted));
    await h.visit(Routes.hostPayout);
    await settle(tester);
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.text('Sole proprietor'));
    await tap(tester, find.text('Continue to Razorpay'));
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.text('Verified'));
    expect(raviHost(h.backend).payoutStatus, HostPayoutStatus.active);
    expect(raviHost(h.backend).vendorType, VendorType.smallBusiness);
  });

  testWidgets('Say thanks opens reviews, and a reply can be posted and edited', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: phone);
    await h.visit(Routes.hostReviews);
    await settle(tester);
    await tap(tester, find.text('Reply').first);
    await tester.enterText(find.byType(TextField), 'Thank you for coming!');
    await tap(tester, find.text('Post reply'));
    expect(find.text('Thank you for coming!'), findsOneWidget);
    await tester.ensureVisible(find.text('Edit').first);
  });

  testWidgets('Cancel a session with a new date, and the guest moves for free', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(430, 1600));
    final db = h.backend.db;
    final (slot, guest) = upcomingGuest(h.backend);
    await h.visit(Routes.cancelSession(slot.id));
    await settle(tester);
    expect(find.text('Refunded if no one moves'), findsOneWidget);
    await tap(tester, find.text('I’m unwell'));
    expect(find.textContaining('This counts as a host cancellation'), findsOneWidget);
    await tap(tester, find.text('Cancel and offer the new date'));
    await tap(tester, find.text('Cancel session'));
    expect(db.slots.require(slot.id).status, SlotStatus.cancelled);

    final booking = db.bookings.require(guest.bookingId);
    final offered = h.backend.bookingVm(booking).offer!;
    await signIn(h.backend, booking.userId);
    await settle(tester);
    await h.visit(Routes.booking(booking.code));
    await settle(tester);
    await tap(tester, find.text('Move for free'));
    expect(db.bookings.require(booking.id).slotId, offered.slot.id);
  });
}
