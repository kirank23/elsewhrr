import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';
import 'package:elsewhrr/features/common/payment_flow.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/booking_states.dart';

void main() {
  late AppHarness h;
  late BookingStates states;

  Future<void> start(WidgetTester tester, {Size size = const Size(390, 844), double scale = 1}) async {
    h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
    states = BookingStates(h.backend);
  }

  Future<T> run<T extends Object>(WidgetTester tester, Future<T> Function() f) async => (await tester.runAsync(f))!;

  String top() => h.router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> settle(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    final e = tester.takeException();
    expect(e, isNull, reason: e is FlutterError ? e.toStringDeep() : '$e');
  }

  Future<void> tap(WidgetTester tester, Finder f, [int seconds = 1]) async {
    await tester.ensureVisible(f.last);
    await tester.pump();
    await tester.tap(f.last);
    await settle(tester, seconds);
  }

  Future<void> tapText(WidgetTester tester, String text, [int seconds = 1]) => tap(tester, find.text(text), seconds);
  Finder button(String start) => find.byWidgetPredicate((w) => w is AppButton && w.label.startsWith(start));

  /// Pays in the mock sheet and picks how it ends.
  Future<void> gateway(WidgetTester tester, String key) async {
    await tapText(tester, 'Google Pay', 2);
    await tester.tap(find.byKey(Key(key)));
    await settle(tester, 1);
  }

  Booking booking(String id) => h.backend.db.bookings.require(id);

  testWidgets('Check dates → Pick date → Checkout → failed → try again → confirmed', (tester) async {
    await start(tester);
    await h.visit(Routes.experience(koliSlug));
    expect(button('Check dates · from ₹'), findsOneWidget);
    expect(find.textContaining('Book'), findsNothing, reason: 'no date is picked yet');
    await tap(tester, button('Check dates'));
    expect(top(), Routes.pickDate(koliSlug));
    await tap(tester, find.bySemanticsLabel('More guests'));
    await tapText(tester, 'Continue');
    expect(top(), startsWith('/checkout/'));
    expect(find.textContaining('× 3 guests'), findsOneWidget, reason: 'guests come along');
    await tap(tester, button('Pay ₹'));
    await gateway(tester, 'gateway_failure');
    expect(top(), startsWith('/payment/'));
    expect(findHeadline('Payment didn’t go through'), findsOneWidget);
    expect(find.text('YOUR 3 SEATS ARE HELD FOR'), findsOneWidget);
    await tapText(tester, 'Try again');
    await gateway(tester, 'gateway_success');
    await settle(tester, 2);
    expect(top(), endsWith('/confirmed'));
    expect(find.text('You’re going!'), findsOneWidget);
  });

  testWidgets('With two sessions the date is picked on the Experience screen', (tester) async {
    await start(tester);
    final db = h.backend.db;
    final keep = states.sessions.where((s) => s.deal == null).take(2).map((s) => s.slot).toList();
    for (final s in db.slots.where((s) => s.experienceId == keep.first.experienceId && !keep.any((k) => k.id == s.id)).toList()) {
      db.slots.put(s.copyWith(status: SlotStatus.cancelled));
    }
    await h.visit(Routes.experience(koliSlug));
    await tap(tester, button('Check dates · from ₹'));
    expect(top(), Routes.experience(koliSlug), reason: 'it scrolls to the dates');
    await tap(tester, find.byWidgetPredicate((w) => w.key is ValueKey<String> && '${(w.key! as ValueKey<String>).value}'.startsWith('session-')));
    final price = button('Book · ₹899');
    expect(price, findsOneWidget);
    await tap(tester, price);
    expect(top(), startsWith('/checkout/'));
    expect(button('Pay ₹899'), findsOneWidget, reason: 'the price on the button is the price to pay');
  });

  testWidgets('Checkout keeps the extras closed until tapped', (tester) async {
    await start(tester);
    await h.visit(Routes.checkout(states.sessions.first.slot.id));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('No booking fee.'), findsOneWidget);
    await tapText(tester, 'Promo code');
    expect(find.text('Apply'), findsOneWidget);
    await tapText(tester, 'Note for the host');
    expect(find.text('Apply'), findsNothing, reason: 'one at a time');
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Checkout works with every row open at 320 dp and 130% text', (tester) async {
    await start(tester, size: const Size(320, 640), scale: 1.3);
    await h.visit(Routes.checkout(states.sessions.first.slot.id));
    for (final row in <String>['Pay with', 'Promo code', 'Note for the host']) {
      await tapText(tester, row);
    }
    await tapText(tester, 'Split with friends');
    expect(find.textContaining('Pick up to'), findsOneWidget);
  });

  testWidgets('A pending UPI payment waits for approval, then confirms by itself', (tester) async {
    await start(tester);
    await h.visit(Routes.checkout(states.sessions.first.slot.id));
    await tap(tester, button('Pay ₹'));
    await gateway(tester, 'gateway_pending');
    expect(findHeadline('Approve it in your UPI app'), findsOneWidget);
    expect(find.textContaining('Google Pay'), findsOneWidget);
    await tapText(tester, 'I’ve approved it');
    expect(findHeadline('Confirming your payment'), findsOneWidget);
    await settle(tester, 18);
    expect(top(), endsWith('/confirmed'));
  });

  testWidgets('Closing the payment sheet stays on Checkout', (tester) async {
    await start(tester);
    final l = Routes.checkout(states.sessions.first.slot.id);
    await h.visit(l);
    await tap(tester, button('Pay ₹'));
    Navigator.of(tester.element(find.text('Google Pay'))).pop();
    await settle(tester);
    expect(top(), l);
    expect(find.textContaining('Seats held for you'), findsOneWidget);
  });

  testWidgets('A full session can’t be booked, and has no waitlist', (tester) async {
    await start(tester);
    final s = states.sessions.first.slot;
    h.backend.db.slots.put(s.copyWith(seatsBooked: s.capacity, status: SlotStatus.full));
    await h.visit(Routes.pickDate(koliSlug, slotId: s.id));
    expect(find.textContaining('This time is full'), findsOneWidget);
    expect(find.textContaining(RegExp('waitlist', caseSensitive: false)), findsNothing);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Continue')).onPressed, isNull);
  });

  testWidgets('Guests stop at 12', (tester) async {
    await start(tester);
    final s = states.sessions.first.slot;
    h.backend.db.slots.put(s.copyWith(capacity: 20, seatsBooked: 0, seatsHeld: 0));
    await h.visit(Routes.pickDate(koliSlug, slotId: s.id));
    await settle(tester);
    for (var i = 0; i < 12; i++) {
      await tap(tester, find.bySemanticsLabel('More guests'));
    }
    expect(find.textContaining('12 guests'), findsOneWidget);
  });

  testWidgets('Waiting for friends: drop one, pay for the rest, confirmed', (tester) async {
    await start(tester);
    final x = await run(tester, states.split);
    await h.visit(Routes.splitWaiting(x.code));
    expect(find.textContaining('2 of 4 paid'), findsOneWidget);
    await tapText(tester, 'Drop a seat');
    await tap(tester, find.widgetWithText(SettingsRow, 'Neha'));
    await tapText(tester, 'Drop seat', 2);
    expect(booking(x.id).guests, 3);
    await tap(tester, button('Pay for Sahil'));
    await gateway(tester, 'gateway_success');
    await settle(tester, 2);
    expect(top(), Routes.bookingConfirmed(x.code));
    expect(booking(x.id).status, BookingStatus.confirmed);
  });

  testWidgets('Waiting for friends opens the confirmation when the last friend pays', (tester) async {
    await start(tester);
    final x = await run(tester, () => states.split(friendsPaid: 2));
    await h.visit(Routes.splitWaiting(x.code));
    final o = (await tester.runAsync(() => MockOrders(states).friend(x)))!;
    await tester.runAsync(() => states.pay(o));
    await settle(tester);
    expect(top(), Routes.bookingConfirmed(x.code));
  });

  testWidgets('A friend pays from the link without an account', (tester) async {
    await start(tester);
    final x = await run(tester, states.split);
    final link = states.links(x).last;
    await tester.runAsync(() => h.backend.setSession(null));
    await h.visit(Routes.pay(states.token(link)));
    expect(findHeadline('Are you in?'), findsOneWidget);
    await tap(tester, button('Pay ₹'));
    await gateway(tester, 'gateway_success');
    await settle(tester, 2);
    expect(top(), Routes.pay(states.token(link)));
    expect(find.textContaining('You’ve paid your share'), findsOneWidget);
  });

  testWidgets('A friend who can’t make it gives up the seat', (tester) async {
    await start(tester);
    final x = await run(tester, states.split);
    await tester.runAsync(() => h.backend.setSession(null));
    await h.visit(Routes.pay(states.token(states.links(x).last)));
    await tapText(tester, 'I can’t make it');
    await tapText(tester, 'Give up my seat', 2);
    expect(find.textContaining('This seat was released'), findsWidgets);
    expect(booking(x.id).guests, 3);
  });

  testWidgets('Change date: a dearer session is paid for first', (tester) async {
    await start(tester);
    final days = states.sessions;
    states.price(days.first.slot, 69900);
    final x = await run(tester, () async {
      final r = await MockOrders(states).on(days.first.slot.id);
      await states.pay(r.order!);
      return booking(r.booking.id);
    });
    await h.visit(Routes.booking(x.code));
    await tapText(tester, 'Change date');
    expect(top(), Routes.changeDate(x.code));
    expect(tester.widget<AppButton>(button('Pick a date')).onPressed, isNull, reason: 'no date is picked for them');
    await tap(tester, find.text('+₹400').first);
    expect(find.textContaining(RegExp('Free cancellation until|no refund for this date')), findsOneWidget);
    await tapText(tester, 'Pay ₹400 and move');
    await gateway(tester, 'gateway_success');
    await settle(tester, 2);
    expect(top(), Routes.booking(x.code));
    expect(booking(x.id).slotId, isNot(x.slotId));
    expect(booking(x.id).totalPaise, x.totalPaise + 40000);
  });

  testWidgets('Change date and cancel show only while the host allows them', (tester) async {
    await start(tester);
    final x = await run(tester, () async => (await states.confirmed()).id);
    final db = h.backend.db;
    Future<void> see({required bool move, required bool cancel, int hours = 1, String? why}) async {
      db.bookings.put(booking(x).copyWith(allowDateChange: move, allowCancellation: cancel, cancellationHours: hours));
      await h.visit(Routes.trips);
      await h.visit(Routes.booking(booking(x).code));
      await settle(tester);
      final open = hours == 1;
      expect(find.text('Change date'), move && open ? findsOneWidget : findsNothing);
      expect(find.textContaining('Cancel and refund'), cancel && open ? findsOneWidget : findsNothing);
      if (why != null) expect(find.textContaining(why), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await see(move: true, cancel: true);
    await see(move: false, cancel: true);
    await see(move: true, cancel: false, why: 'doesn’t allow cancellation');
    await see(move: true, cancel: true, hours: 9999, why: 'The time to cancel ended');
  });

  testWidgets('Cancel and refund ends on Booking cancelled', (tester) async {
    await start(tester);
    final x = await run(tester, () => states.split(friendsPaid: 3));
    await h.visit(Routes.booking(x.code));
    await settle(tester);
    await tapText(tester, 'Weather');
    await tap(tester, button('Cancel and refund ₹2,877'));
    await tapText(tester, 'Yes, cancel', 2);
    expect(top(), Routes.bookingCancelled(x.code));
    expect(booking(x.id).cancelReason, 'Weather');
    expect(findHeadline('Refund on its way'), findsOneWidget);
    expect(find.text('₹2,877'), findsOneWidget);
    expect(find.textContaining('MONSOON20 code can be used again'), findsOneWidget);
    await settle(tester, 3);
    expect(find.text('Refunds sent to banks'), findsOneWidget);
  });

  testWidgets('Reviews and a friend’s next trip lead to Pick date', (tester) async {
    await start(tester);
    await h.visit(Routes.experienceReviews(koliSlug));
    await tap(tester, button('Check dates'));
    expect(top(), Routes.pickDate(koliSlug));
    await run(tester, () async {
      final x = await states.confirmed();
      h.backend.db.bookingGuests.put(BookingGuest(id: 'aditi-going', bookingId: x.id, userId: SeedIds.user('aditi'), name: 'Aditi Rao', qrToken: 'qr_test'));
      return x;
    });
    await h.visit(Routes.friend('aditi.rao'));
    expect(find.text('Going next'), findsOneWidget);
    await tap(tester, find.widgetWithText(AppButton, 'Join').first);
    expect(top(), '/experience/$koliSlug/dates');
  });

  testWidgets('Every booking state fits 320 dp at 130% text', (tester) async {
    await start(tester, size: const Size(320, 640), scale: 1.3);
    final (waiting, done, gone, failed, pending) = await run(tester, () async {
      final waiting = await states.split();
      final done = await states.confirmed();
      final gone = await states.cancelled();
      final failed = await states.order();
      await states.pay(failed.order!, PaymentOutcomeKind.failure);
      final pending = await states.order();
      return (waiting, done, gone, failed, pending);
    });
    states.price(states.sessions.last.slot, 69900);
    for (final l in <String>[
      Routes.pickDate(koliSlug),
      Routes.splitWaiting(waiting.code),
      Routes.pay(states.token(states.links(waiting).last)),
      Routes.booking(waiting.code),
      Routes.booking(done.code),
      Routes.changeDate(done.code),
      Routes.bookingConfirmed(done.code),
      Routes.booking(gone.code),
      Routes.bookingCancelled(gone.code),
      Routes.payment(failed.order!.orderId),
      Routes.payment(pending.order!.orderId),
    ]) {
      expect(await h.visit(l), l);
      expect(find.byType(ErrorState), findsNothing, reason: l);
      for (final s in find.byType(Scrollable).evaluate().toList()) {
        final p = (s as StatefulElement).state as ScrollableState;
        if (p.position.axis == Axis.vertical) p.position.jumpTo(p.position.maxScrollExtent);
      }
      await settle(tester);
    }
    h.router.go(Routes.payment(pending.order!.orderId), extra: const PaymentHint(needsApproval: true, payTo: 'rohan.sharma.longname@okhdfcbank'));
    await settle(tester);
  });
}

/// Orders the state helper doesn't cover.
extension type MockOrders(BookingStates s) {
  Future<OrderResult> on(String slotId) async => (await s.bookings.createOrder(CheckoutRequest(slotId: slotId, guests: 2))).fold((v) => v, (f) => throw f);
  Future<GatewayOrder> friend(Booking x) async =>
      (await s.payments.orderForShare(s.token(s.links(x).firstWhere((l) => l.status == ShareStatus.pending)))).fold((v) => v, (f) => throw f);
}
