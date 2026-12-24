import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/money.dart';
import 'package:elsewhrr/core/paging.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/features/admin/admin_page.dart';
import 'package:elsewhrr/features/tour/product_tour.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

const Size _phone = Size(390, 844);
const Size _tall = Size(430, 2600);

/// A 1×1 picture.
const String _pixel = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

Future<void> _settle(WidgetTester tester, [int seconds = 1]) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
  expect(tester.takeException(), isNull);
}

Future<void> _tap(WidgetTester tester, String text) async {
  final f = find.text(text).last;
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

void main() {
  group('Paging', () {
    test('cuts pages and falls back to the last one', () {
      final all = List<int>.generate(45, (i) => i);
      final p = Paged<int>.of(all, page: 2);
      expect((p.items.length, p.first, p.last, p.pages), (5, 41, 45, 3));
      expect(Paged<int>.of(all, page: 9).page, 2);
      expect((Paged<int>.of(const <int>[]).pages, Paged<int>.of(const <int>[]).first), (1, 0));
    });

    testWidgets('Show more adds a page, and a new filter starts over', (tester) async {
      Future<void> pump(Object key) => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ShowMore<int>(
                    items: List<int>.generate(45, (i) => i),
                    resetKey: key,
                    builder: (_, shown) => Text('n=${shown.length}'),
                  ),
                ),
              ),
            ),
          );
      await pump('a');
      expect(find.text('n=20'), findsOneWidget);
      await tester.tap(find.text('Show more'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Show more'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('n=45'), findsOneWidget);
      expect(find.text('Show more'), findsNothing);
      await pump('b');
      expect(find.text('n=20'), findsOneWidget);
    });
  });

  group('Repositories', () {
    late MockBackend b;
    late ProviderContainer c;

    setUp(() async {
      (b, _, _) = await testBackend();
      c = ProviderContainer(overrides: [mockBackendProvider.overrideWithValue(b)]);
    });
    tearDown(() => c.dispose());

    Future<void> asAdmin() async {
      final id = b.db.userRoles.where((r) => r.role == AppRole.adminFinance).first.userId;
      await signIn(b, id);
    }

    test('bookings are found by session day, status and page', () async {
      await asAdmin();
      final repo = c.read(adminRepositoryProvider);
      final everything = (await repo.searchBookings(const BookingQuery())).valueOrNull!;
      expect(everything.total, b.db.bookings.all.length);
      expect(everything.items.length, Paged.defaultPageSize);
      final second = (await repo.searchBookings(const BookingQuery(page: 1))).valueOrNull!;
      expect(second.items.map((x) => x.booking.id).toSet().intersection(everything.items.map((x) => x.booking.id).toSet()), isEmpty);

      final day = everything.items.first.slotStart.istDate;
      final one =
          (await repo.searchBookings(BookingQuery(from: DateTime(day.year, day.month, day.day), to: DateTime(day.year, day.month, day.day)))).valueOrNull!;
      expect(one.total, b.db.bookings.where((x) => b.db.slots.require(x.slotId).startsAt.istDate == day).length);
      expect(one.items.every((x) => x.slotStart.istDate == day), isTrue);

      final done = (await repo.searchBookings(const BookingQuery(status: BookingStatus.completed))).valueOrNull!;
      expect(done.items.every((x) => x.booking.status == BookingStatus.completed), isTrue);
    });

    test('bookings by the day they were booked', () async {
      await asAdmin();
      final day = b.db.bookings.all.map((x) => x.createdAt.istDate).reduce((a, c) => a.isAfter(c) ? a : c);
      final r = (await c.read(adminRepositoryProvider).searchBookings(BookingQuery(from: day, to: day, byBookedDay: true))).valueOrNull!;
      expect(r.total, b.db.bookings.where((x) => x.createdAt.istDate == day).length);
      expect(r.items.every((x) => x.booking.createdAt.istDate == day), isTrue);
    });

    test('sales for a year are its months added up, and a search narrows them', () async {
      await asAdmin();
      final repo = c.read(adminRepositoryProvider);
      Future<SalesVm> sales(DateTime from, DateTime to, [String text = '']) async =>
          (await repo.sales(SalesQuery(from: from, to: to, text: text))).valueOrNull!;
      final year = await sales(DateTime.utc(2025), DateTime.utc(2025, 12, 31));
      expect((year.byMonth, year.gmvPoints.length), (true, 12));
      expect(year.bookings, greaterThan(0));
      for (final (i, p) in year.gmvPoints.indexed) {
        final m = await sales(DateTime.utc(2025, i + 1), DateTime.utc(2025, i + 2, 0));
        expect(m.byMonth, isFalse);
        expect((m.gmvPaise, m.bookings), (p.value, year.bookingPoints[i].value), reason: '${p.day}');
        expect(m.gmvPoints.fold<int>(0, (a, x) => a + x.value), m.gmvPaise);
      }
      final ravi = await sales(DateTime.utc(2025), DateTime.utc(2025, 12, 31), 'koliwada');
      expect(ravi.bookings, inExclusiveRange(0, year.bookings));
      expect((await sales(DateTime.utc(2030), DateTime.utc(2030, 12, 31))).bookings, 0);
    });

    test('payouts between two days', () async {
      await asAdmin();
      final repo = c.read(adminRepositoryProvider);
      final from = DateTime.utc(2025, 11), to = DateTime.utc(2025, 11, 30);
      final nov = await repo.watchPayouts(PayoutQuery(from: from, to: to)).first;
      expect(nov.total, greaterThan(0));
      expect(nov.items.every((p) => p.payout.paidAt!.istDate.month == 11), isTrue);
      expect((await repo.watchPayouts(const PayoutQuery()).first).total, greaterThan(nov.total));
    });

    test('listing reviews: search, dates, and the next one waiting', () async {
      await asAdmin();
      final repo = c.read(listingReviewRepositoryProvider);
      final all = await repo.watchReviews(const ListingReviewQuery()).first;
      expect(all.total, 3);
      final first = all.items.first;
      final found = await repo.watchReviews(ListingReviewQuery(text: first.experience.title.toUpperCase())).first;
      expect(found.items.map((r) => r.review.id), contains(first.review.id));
      expect((await repo.watchReviews(const ListingReviewQuery(text: 'zzzz')).first).total, 0);
      final day = first.review.submittedAt.istDate;
      expect((await repo.watchReviews(ListingReviewQuery(from: day, to: day)).first).items.every((r) => r.review.submittedAt.istDate == day), isTrue);
      // Next walks the whole queue and comes round to the start.
      var id = first.review.id;
      final seen = <String>[];
      for (var i = 0; i < 3; i++) {
        id = (await repo.watchNextWaiting(id).first)!;
        seen.add(id);
      }
      expect(seen, <String>[all.items[1].review.id, all.items[2].review.id, first.review.id]);
    });

    test('a host’s months and payouts add up', () async {
      await signIn(b, SeedIds.ravi, hostMode: true);
      final host = c.read(hostRepositoryProvider);
      final vm = await host.watchEarnings().first;
      final all = await host.watchPayouts(const HostPayoutQuery(pageSize: 100000)).first;
      expect(vm.months.last.month, DateTime.utc(2025, 12));
      expect(
        vm.months.fold<int>(0, (a, m) => a + m.paidPaise),
        all.items.where((p) => p.payout.status == PayoutStatus.paid).fold<int>(0, (a, p) => a + p.payout.amountPaise),
      );
      for (final m in vm.months) {
        final paid = await host.watchPayouts(HostPayoutQuery(month: m.month, status: PayoutStatus.paid, pageSize: 100000)).first;
        expect(paid.items.fold<int>(0, (a, p) => a + p.payout.amountPaise), m.paidPaise, reason: '${m.month}');
      }
      final code = all.items.first.booking.code;
      expect((await host.watchPayouts(HostPayoutQuery(text: code.toLowerCase())).first).items.map((p) => p.booking.code).toSet(), <String>{code});
    });

    test('scratch cards go when switched off and come back when on', () async {
      final promos = c.read(promoRepositoryProvider);
      Future<int> cards() async {
        await signIn(b, SeedIds.rohan);
        return (await promos.myCodes()).valueOrNull!.where((p) => p.toScratch).length;
      }

      final before = await cards();
      expect(before, greaterThan(0));
      await asAdmin();
      expect((await c.read(adminRepositoryProvider).setScratchCardsOn(false)).failureOrNull, isNull);
      expect(await cards(), 0);
      expect((await c.read(adminRepositoryProvider).setScratchCardsOn(true)).failureOrNull, isNotNull, reason: 'admins only');
      await asAdmin();
      await c.read(adminRepositoryProvider).setScratchCardsOn(true);
      expect(await cards(), before);
    });

    test('a phone number can be added once, never changed', () async {
      await signIn(b, SeedIds.rohan);
      final repo = c.read(profileRepositoryProvider);
      expect((await repo.addPhone(phone: '9811122233', otp: '123456')).failureOrNull?.code, 'phone_locked');
      b.db.profiles.put(b.db.profiles.require(SeedIds.rohan).copyWith(phoneE164: null));
      expect((await repo.addPhone(phone: '9811122233', otp: '123456')).valueOrNull?.phoneE164, '+919811122233');
      expect((await repo.addPhone(phone: '9811122234', otp: '123456')).failureOrNull?.code, 'phone_locked');
    });

    test('an admin’s rate for one host reaches that host’s rate history', () async {
      final host = b.db.hosts.firstWhere((h) => h.userId == SeedIds.ravi)!;
      final repo = c.read(commissionRepositoryProvider);
      await signIn(b, SeedIds.ravi, hostMode: true);
      final paying = (await repo.forMyHost()).valueOrNull!.current.rateBps;
      final from = startOfIstDay(b.clock.now()).add(const Duration(days: 7));
      Future<AppFailure?> set(int bps) async =>
          (await repo.scheduleChange(scope: CommissionScope.host, hostId: host.id, rateBps: bps, effectiveFrom: from, reason: 'Thank you')).failureOrNull;
      expect(await set(1000), isNotNull, reason: 'a host can’t change rates');
      await asAdmin();
      expect(await set(paying + 100), isNotNull, reason: 'a raise needs 30 days');
      expect(await set(1000), isNull);
      expect(b.db.commissionNotices.where((n) => n.hostId == host.id && n.newRateBps == 1000).single.oldRateBps, paying);
      await signIn(b, SeedIds.ravi, hostMode: true);
      expect((await repo.forMyHost()).valueOrNull!.history.where((r) => r.scope == CommissionScope.host && r.rateBps == 1000), hasLength(1));
    });
  });

  testWidgets('The tour shows once for a new account, and again from Help', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: _phone);
    await h.visit(Routes.explore);
    expect(find.byType(ProductTour), findsNothing);
    h.backend.setTourDue(SeedIds.rohan, true);
    await _settle(tester);
    expect(find.text('Find your plan'), findsOneWidget);
    for (final next in <String>['Let us plan it', 'Collect stamps', 'Keep your tickets', 'Host your own']) {
      await _tap(tester, 'Next');
      expect(find.text(next), findsOneWidget);
    }
    await _tap(tester, 'Start');
    expect(find.byType(ProductTour), findsNothing);
    expect(h.backend.tourDue(SeedIds.rohan), isFalse);
    await h.visit(Routes.help);
    await _tap(tester, 'Take the app tour');
    await _tap(tester, 'Skip');
    expect(find.byType(ProductTour), findsNothing);
  });

  testWidgets('The tour fits a small phone with large text', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 568), textScale: 1.6);
    h.backend.setTourDue(SeedIds.rohan, true);
    await h.visit(Routes.explore);
    await _settle(tester);
    for (var i = 0; i < 4; i++) {
      await _tap(tester, 'Next');
    }
    expect(find.text('Host your own'), findsOneWidget);
  });

  testWidgets('Pictures from the admin panel show on See all', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: _tall);
    h.backend.setSeeAllImages(SeeAllRow.all, <String>[_pixel]);
    await h.visit(Routes.explore);
    await _settle(tester);
    expect(find.byWidgetPredicate((w) => w is ExperienceImage && w.url == _pixel, skipOffstage: false), findsOneWidget);
  });

  testWidgets('Home hides For you until there is something in it', (tester) async {
    final h = await AppHarness.pump(tester, size: _tall);
    await h.visit(Routes.explore);
    await _settle(tester);
    expect(find.textContaining('FOR YOU'), findsNothing);
    expect(find.text('For you'), findsNothing);
    expect(find.text('All experiences'), findsOneWidget);
  });

  testWidgets('Earnings: a month, a search and a status narrow the payouts', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: _tall);
    await h.visit(Routes.hostEarnings);
    await _settle(tester);
    expect(find.text('Payouts in December'), findsOneWidget);
    await _tap(tester, 'All time');
    expect(find.text('Payouts'), findsOneWidget);
    expect(find.textContaining('1–10 of'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Next page'));
    await _settle(tester);
    expect(find.textContaining('11–'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nothing like this');
    await _settle(tester);
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('Bookings: search narrows the list, and clearing brings it back', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: _tall);
    await h.visit(Routes.trips);
    await _settle(tester);
    expect(find.text('Koli village sunrise walk'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'camping');
    await _settle(tester);
    expect(find.text('Koli village sunrise walk'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await _settle(tester);
    await _tap(tester, 'Clear filters');
    expect(find.text('Koli village sunrise walk'), findsOneWidget);
  });

  testWidgets('Admin: a rate for one host starts with finding the host', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: _tall);
    await h.visit(Routes.adminCommission);
    await _settle(tester);
    await tester.tap(find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Schedule a rate change'));
    await _settle(tester);
    await tester.tap(find.widgetWithText(AppChip, 'Host-specific').last);
    await _settle(tester);
    await tester.enterText(find.descendant(of: find.widgetWithText(AppTextField, 'Find a host'), matching: find.byType(TextField)), 'koliwada');
    await _settle(tester);
    final chip = find.widgetWithText(AppChip, 'Ravi · Koliwada Walks');
    await tester.tap(chip);
    await _settle(tester);
    expect(tester.widget<AppChip>(chip).selected, isTrue);
  });

  testWidgets('Overview: a year shows monthly charts, and arrows step back', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: const Size(430, 3600));
    await h.visit(Routes.admin);
    await _settle(tester);
    expect(find.text('GMV per day'), findsOneWidget);
    await _tap(tester, 'Year');
    expect(find.text('GMV per month'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    await tester.tap(find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Earlier year'));
    await _settle(tester);
    expect(find.text('2024'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await _settle(tester);
    expect(find.text('Nothing in these dates'), findsNWidgets(2));
  });

  testWidgets('Listing reviews: search, clear, then Next to the following listing', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: _tall);
    await h.visit(Routes.adminListings);
    await _settle(tester);
    expect(find.text('3 listings'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await _settle(tester);
    await _tap(tester, 'Clear filters');
    expect(find.text('3 listings'), findsOneWidget);
    await tester.tap(find.byType(AdminRow).first);
    await _settle(tester);
    await _tap(tester, 'Next');
    expect(find.text('Listing review'), findsWidgets);
  });

  testWidgets('Admin bookings: date and status filters, then clear', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: _tall);
    await h.visit(Routes.adminBookings);
    await _settle(tester);
    final all = Money.groupIndian(h.backend.db.bookings.all.length);
    expect(find.text('$all bookings'), findsOneWidget);
    await _tap(tester, 'Last 30 days');
    await _settle(tester);
    expect(find.textContaining('by session day'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await _settle(tester);
    await _tap(tester, 'Clear filters');
    await _settle(tester);
    expect(find.text('$all bookings'), findsOneWidget);
  });

  test('an empty rating star never draws as the full one', () {
    expect(AppIcon.emojiFor(Icons.star_outline_rounded), isNull);
  });
}
