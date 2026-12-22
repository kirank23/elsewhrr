import 'package:elsewhrr/app/app.dart';
import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_booking_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/common/customer_providers.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Milestone 3 screens: loaded, empty, error and offline, at 320 dp wide
/// with 130% text, with no overflow or framework error.
List<String> customerLocations(MockBackend b) {
  final db = b.db;
  final now = b.now;
  final confirmed =
      db.bookings.firstWhere((x) => x.userId == SeedIds.rohan && x.status == BookingStatus.confirmed) ??
      db.bookings.firstWhere((x) => x.userId == SeedIds.rohan)!;
  final awaiting = db.bookings.firstWhere((x) => x.userId == SeedIds.rohan && x.status == BookingStatus.awaitingFriends);
  final share = db.paymentShares.firstWhere((s) => s.paymentLinkUrl != null)!;
  final slot = db.slots.all.firstWhere((s) => s.startsAt.isAfter(now) && s.capacity - s.seatsBooked - s.seatsHeld > 2);
  return <String>[
    Routes.explore,
    Routes.plan,
    Routes.trips,
    Routes.search(),
    Routes.search(query: 'walk'),
    Routes.searchResults(<String, String>{'city': SeedIds.mumbai, 'cityName': 'Mumbai'}),
    Routes.experience('koli-village-sunrise-walk'),
    Routes.experience('mystery-saturday-south-bombay'),
    Routes.experienceReviews('koli-village-sunrise-walk'),
    Routes.pickDate('koli-village-sunrise-walk'),
    Routes.deals,
    Routes.mystery,
    Routes.wishlist,
    Routes.checkout(slot.id),
    Routes.booking(confirmed.code),
    Routes.bookingConfirmed(confirmed.code),
    Routes.tripDay(confirmed.code),
    if (awaiting != null) Routes.booking(awaiting.code),
    if (awaiting != null) Routes.splitWaiting(awaiting.code),
    Routes.pay(Uri.parse(share.paymentLinkUrl!).pathSegments.last),
    Routes.paymentMethods,
    Routes.promoCodes,
    Routes.credits,
    Routes.payments,
  ];
}

void main() {
  const phone = Size(320, 640);

  testWidgets('Rohan: every customer screen at 320 dp and 130% text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone, textScale: 1.3);
    for (final l in customerLocations(h.backend)) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: 'no error state on $l');
    }
  });

  testWidgets('Rohan on a tablet: two-pane trips and grid search', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(1024, 768));
    for (final l in <String>[Routes.trips, Routes.search(), Routes.explore, Routes.wishlist, Routes.experience('koli-village-sunrise-walk')]) {
      await h.visit(l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
    }
  });

  testWidgets('Kabir (new user): empty states instead of errors', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: phone, textScale: 1.3);
    await h.visit(Routes.trips);
    expect(findHeadline('No upcoming bookings'), findsOneWidget);
    await h.visit(Routes.wishlist);
    expect(findHeadline('Nothing saved yet'), findsOneWidget);
    await h.visit(Routes.payments);
    expect(findHeadline('No payments yet'), findsOneWidget);
    await h.visit(Routes.credits);
    await h.visit(Routes.paymentMethods);
    await h.visit(Routes.explore);
    expect(find.byType(ErrorState), findsNothing);
  });

  for (final still in <bool>[false, true]) {
    testWidgets('My trips: each empty tab has its own picture, ${still ? 'still with reduced motion' : 'moving'}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: phone);
      await h.visit(Routes.trips);
      for (final (tab, scene) in <(String, WelcomeScene)>[('Upcoming', WelcomeScene.taxi), ('Past', WelcomeScene.photos), ('Cancelled', WelcomeScene.sail)]) {
        await tester.tap(find.text(tab));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        ScenePainter painter() => tester
            .widgetList<CustomPaint>(find.descendant(of: find.byType(SceneCards), matching: find.byType(CustomPaint)))
            .map((p) => p.painter)
            .whereType<ScenePainter>()
            .single;
        expect(painter().scene, scene);
        final before = painter().clock.value;
        await tester.pump(const Duration(milliseconds: 700));
        expect(painter().clock.value, still ? before : isNot(before));
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Coupons are scratch cards, card offers are not', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone);
    final repo = MockPromoRepository(h.backend, MockFunctions(h.backend));
    final usable = (await tester.runAsync(repo.myCodes))!.valueOrNull!.where((v) => v.toScratch).toList();
    expect(usable.length, greaterThan(1));
    final first = usable.first.promo, second = usable[1].promo;
    h.backend.setCardOffer(second.id, true);
    // Home may have loaded the codes already.
    ProviderScope.containerOf(tester.element(find.byType(ElsewhrrApp))).invalidate(myPromosProvider);

    Future<void> wait() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(tester.takeException(), isNull);
    }

    await h.visit(Routes.promoCodes);
    await wait();
    expect(find.text(first.code), findsNothing);
    expect(find.text(second.code), findsOneWidget, reason: 'a card offer shows openly');

    await tester.tap(find.text('Scratch to reveal').first);
    await wait();
    final card = tester.getRect(find.byType(ScratchCard));
    final finger = await tester.startGesture(card.topLeft + const Offset(20, 25));
    await finger.moveTo(card.topRight + const Offset(-20, 25));
    await tester.pump();
    expect(find.text('Copy code'), findsNothing, reason: 'one swipe is not enough');
    for (final y in <double>[65, 105, 145]) {
      await finger.moveTo(card.topLeft + Offset(20, y));
      await finger.moveTo(card.topRight + Offset(-20, y));
    }
    await finger.up();
    await wait();
    expect(find.byType(ScratchCard), findsOneWidget, reason: 'the sheet stays put while scratching down');
    expect(find.text('Copy code'), findsOneWidget);
    await tester.tap(find.text('Copy code'));
    await wait();
    expect(find.text(first.code), findsOneWidget, reason: 'it stays scratched');
    expect((await tester.runAsync(repo.myCodes))!.valueOrNull!.firstWhere((v) => v.promo.id == first.id).toScratch, isFalse);
  });

  testWidgets('Offline: cached screens show the banner; uncached ones an offline message', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone);
    await h.visit(Routes.explore);
    await h.visit(Routes.promoCodes);
    h.backend.fault.update(h.backend.fault.settings.copyWith(offline: true));
    await h.visit(Routes.trips);
    expect(find.byType(OfflineBanner), findsWidgets);
    await h.visit(Routes.promoCodes);
    expect(find.byType(OfflineBanner), findsWidgets);
    expect(find.byType(ErrorState), findsNothing);
    await h.visit(Routes.deals);
    expect(find.byType(ErrorState).evaluate().isNotEmpty || find.byType(OfflineBanner).evaluate().isNotEmpty, isTrue);
  });

  testWidgets('Error: a failed request shows Retry, which recovers', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: phone);
    await h.visit(Routes.paymentMethods);
    h.backend.fault.update(h.backend.fault.settings.copyWith(failNext: true));
    await h.visit(Routes.promoCodes);
    expect(find.byType(ErrorState), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ErrorState), findsNothing);
  });
}
