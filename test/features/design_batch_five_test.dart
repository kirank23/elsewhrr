import 'dart:async';

import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/asset_catalog.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/local/saved_tickets.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/app_harness.dart';
import '../support/safety_states.dart';
import '../support/test_backend.dart';

class _NoSignal extends Mock implements BookingRepository {}

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// A confirmed upcoming booking of Rohan's, and everything of theirs.
  Future<(List<BookingDetailVm>, BookingDetailVm)> rohans() async {
    final (b, _, _) = await testBackend();
    await signIn(b, SeedIds.rohan);
    SafetyStates(b); // Tomorrow's Koli walk, confirmed.
    final all = <BookingDetailVm>[
      for (final x in b.db.bookings.where((x) => x.userId == SeedIds.rohan)) b.bookingVm(x),
    ];
    return (all, all.firstWhere((t) => t.booking.status == BookingStatus.confirmed && t.slot.endsAt.isAfter(testNow)));
  }

  _NoSignal noSignal() {
    final repo = _NoSignal();
    when(repo.watchMyTrips).thenAnswer((_) => Stream<List<BookingDetailVm>>.error(const AppFailure.offline()));
    when(() => repo.watchBooking(any())).thenAnswer((_) => Stream<BookingDetailVm?>.error(const AppFailure.offline()));
    return repo;
  }

  group('Saved tickets', () {
    test('come back whole after a restart, without anyone else’s private details', () async {
      final (all, t) = await rohans();
      final vault = MemoryTicketVault();
      await SavedTickets(vault).save(SeedIds.rohan, all, testNow);
      final back = await SavedTickets(vault).of(SeedIds.rohan, testNow);
      expect(back.every((x) => x.booking.status == BookingStatus.confirmed), isTrue);
      final s = back.firstWhere((x) => x.booking.id == t.booking.id);
      expect(s.booking, t.booking);
      expect(s.slot, t.slot);
      expect(s.experience.meetingPointName, t.experience.meetingPointName);
      expect(s.host, t.host);
      expect(s.guests.firstWhere((g) => g.isOrganiser).qrToken, t.guests.firstWhere((g) => g.isOrganiser).qrToken);
      expect(s.hostProfile.phoneE164, isNull);
      for (final g in t.guests.where((g) => !g.isOrganiser && g.userId != SeedIds.rohan)) {
        expect(vault.contents, isNot(contains(g.qrToken)));
      }
    });

    test('belong to one person, end with the session, and go at log-out', () async {
      final (all, t) = await rohans();
      final vault = MemoryTicketVault();
      final saved = SavedTickets(vault);
      await saved.save(SeedIds.rohan, all, testNow);
      expect(await saved.of(SeedIds.asha, testNow), isEmpty);
      final after = await saved.of(SeedIds.rohan, t.slot.endsAt.add(const Duration(minutes: 1)));
      expect(after.any((x) => x.booking.id == t.booking.id), isFalse);
      unawaited(saved.save(SeedIds.rohan, all.reversed.toList(), testNow));
      await saved.clear();
      expect(vault.contents, isNull);
    });

    test('unreadable data is ignored', () async {
      expect(await SavedTickets(MemoryTicketVault()..contents = '{"user":1').of(SeedIds.rohan, testNow), isEmpty);
    });
  });

  group('orSaved', () {
    test('live data replaces the saved copy', () async {
      final live = StreamController<String>();
      final seen = <String>[];
      final sub = orSaved(live.stream, saved: () async => 'saved', isOffline: () => true, wait: const Duration(milliseconds: 5)).listen(seen.add);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      live.add('live');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(seen, <String>['saved', 'live']);
      await sub.cancel();
      await live.close();
    });

    test('other failures don’t show old data', () async {
      expect(
        orSaved(Stream<String>.error(const AppFailure.server()), saved: () async => 'saved', isOffline: () => false),
        emitsError(isA<AppFailure>()),
      );
    });
  });

  testWidgets('With no signal after a restart, the ticket and the booking list still open', (tester) async {
    late List<BookingDetailVm> all;
    late BookingDetailVm t;
    final vault = MemoryTicketVault();
    await tester.runAsync(() async {
      (all, t) = await rohans();
      await SavedTickets(vault).save(SeedIds.rohan, all, testNow);
    });
    final h = await AppHarness.pump(
      tester,
      userId: SeedIds.rohan,
      size: const Size(390, 2400),
      overrides: [
        bookingRepositoryProvider.overrideWithValue(noSignal()),
        savedTicketsProvider.overrideWithValue(SavedTickets(vault)),
        deviceOnlineProvider.overrideWith((ref) => Stream<bool>.value(false)),
      ],
    );
    await h.visit(Routes.tripDay(t.booking.code));
    await settle(tester);
    expect(find.byType(QrCard), findsOneWidget);
    expect(find.byType(OfflineBanner), findsWidgets);
    expect(find.textContaining(t.experience.meetingPointName), findsWidgets);
    expect(find.text('Call ${t.host.displayName.split(' ').first}'), findsOneWidget);
    await h.visit(Routes.trips);
    await settle(tester);
    expect(find.text(t.experience.title), findsWidgets);
  });

  testWidgets('The app saves tickets as it goes, and removes them at log-out', (tester) async {
    final vault = MemoryTicketVault();
    final h = await AppHarness.pump(
      tester,
      userId: SeedIds.rohan,
      size: const Size(390, 844),
      overrides: [savedTicketsProvider.overrideWithValue(SavedTickets(vault))],
    );
    await settle(tester);
    expect(vault.contents, contains(SeedIds.rohan));
    await tester.runAsync(() => h.backend.setSession(null));
    await settle(tester);
    expect(vault.contents, isNull);
  });

  testWidgets('Losing the network shows the offline banner; getting it back hides it', (tester) async {
    final net = StreamController<bool>();
    addTearDown(net.close);
    final h = await AppHarness.pump(
      tester,
      userId: SeedIds.rohan,
      size: const Size(390, 844),
      overrides: [deviceOnlineProvider.overrideWith((ref) => net.stream)],
    );
    net.add(true);
    await h.visit(Routes.trips);
    await settle(tester);
    expect(find.byType(OfflineBanner), findsNothing);
    net.add(false);
    await settle(tester);
    expect(find.byType(OfflineBanner), findsOneWidget);
    net.add(true);
    await settle(tester);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  group('Photos', () {
    test('a stock photo is only on listings that match it', () async {
      final (b, _, _) = await testBackend();
      String cover(String slug) => b.coverImage(SeedIds.experience(slug));
      expect(cover('waterfall-rappel-karjat'), isNot(contains('assets/location')));
      expect(cover('clay-and-chai-bandra'), isNot(contains('assets/location')));
      expect(cover('nahargarh-sunset-trek'), isNot(contains('assets/location')));
      expect(cover('pottery-wheel-bandra'), contains('assets/location'));
    });

    testWidgets('steps have numbers, not pictures, and missing photos aren’t paged through', (tester) async {
      AssetCatalog.debugSet(<String>{});
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 6000));
      await h.visit(Routes.experience('koli-village-sunrise-walk'));
      await settle(tester);
      expect(find.text('What you’ll do'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is ExperienceImage && w.alt.isEmpty), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^Photo \d+ of ')), findsNothing);
    });
  });
}
