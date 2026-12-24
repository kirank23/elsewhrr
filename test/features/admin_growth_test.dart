import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

Future<void> _settle(WidgetTester tester, [int seconds = 1]) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
  expect(tester.takeException(), isNull);
}

Finder _field(String label) => find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(TextField));

void main() {
  group('Repositories', () {
    late MockBackend b;
    late ProviderContainer c;
    AdminRepository repo() => c.read(adminRepositoryProvider);

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      (b, _, _) = await testBackend();
      c = ProviderContainer(overrides: [mockBackendProvider.overrideWithValue(b)]);
      await signIn(b, SeedIds.asha);
    });
    tearDown(() => c.dispose());

    PromoCode usedPromo() => b.db.promoCodes.firstWhere(
      (p) => !p.requiresEntitlement && b.db.promoRedemptions.firstWhere((r) => r.promoCodeId == p.id) != null,
    )!;

    test('deleting a used code hides it but keeps its bookings’ history', () async {
      final p = usedPromo();
      final reds = b.db.promoRedemptions.where((r) => r.promoCodeId == p.id).length;
      expect((await repo().deletePromo(p.id)).isOk, isTrue);
      expect((await repo().watchPromos().first).any((x) => x.promo.id == p.id), isFalse);
      expect(b.db.promoCodes.require(p.id).isActive, isFalse);
      expect(b.db.promoRedemptions.where((r) => r.promoCodeId == p.id).length, reds);
      // Its name can't come back meaning something else.
      expect((await repo().savePromo(p.copyWith(id: '', deletedAt: null))).isOk, isFalse);
    });

    test('an unused code is really gone', () async {
      final made = (await repo().savePromo(usedPromo().copyWith(id: '', code: 'NEVERUSED', usedCount: 0))).valueOrNull!;
      expect((await repo().deletePromo(made.id)).isOk, isTrue);
      expect(b.db.promoCodes.get(made.id), isNull);
    });

    test('a code stops once its budget is spent', () async {
      final p = usedPromo();
      final given = b.promoGiven(p.id);
      expect(given, greaterThan(0));
      Future<bool> spent(int budget) async {
        b.db.promoCodes.put(p.copyWith(budgetPaise: budget));
        return (await repo().watchPromos().first).firstWhere((x) => x.promo.id == p.id).spent;
      }

      expect(await spent(given), isTrue);
      expect(await spent(given + 100000000), isFalse);
    });

    test('a new area is coming soon until it has a quest, and is on the map', () async {
      final city = b.db.cities.firstWhere((x) => x.slug == 'mumbai')!;
      Future<Area?> add(String name) async => (await repo().saveArea(cityId: city.id, name: name, lat: 18.93, lng: 72.835)).valueOrNull;
      final a = (await add('Kala Ghoda Lanes'))!;
      expect(a.slug, 'kala-ghoda-lanes');
      expect(await add('kala ghoda lanes'), isNull, reason: 'already there');

      final passport = c.read(passportRepositoryProvider);
      final map = await passport.cityMap('mumbai');
      expect(map.area(a.slug)?.name, 'Kala Ghoda Lanes');
      expect(map.areas.where((x) => x.id == a.slug).length, 1);
      expect((await passport.cityPassport('mumbai')).areas[a.slug]!.isLive, isFalse);

      final from = b.db.areaQuests.firstWhere((q) => q.isLive && q.kind != AreaQuestKind.seasonal)!;
      expect((await repo().saveAreaQuest(from.copyWith(id: '', areaId: a.id, title: 'Find the blue synagogue'))).isOk, isTrue);
      expect((await passport.cityPassport('mumbai')).areas[a.slug]!.isLive, isTrue);
      expect((await passport.area(a.slug)).quests.single.title, 'Find the blue synagogue');
    });

    test('analytics: the parts add up, and match the sales figures', () async {
      final today = b.clock.now().istDate;
      final from = DateTime.utc(today.year, today.month, today.day - 59);
      Future<AnalyticsVm> get({String? city, String text = ''}) async =>
          (await repo().analytics(AnalyticsQuery(from: from, to: today, cityId: city, text: text))).valueOrNull!;
      final all = await get();
      final sales = (await repo().sales(SalesQuery(from: from, to: today))).valueOrNull!;
      expect(all.now.gmvPaise, greaterThan(0));
      expect((all.now.gmvPaise, all.now.bookings, all.now.commissionPaise), (sales.gmvPaise, sales.bookings, sales.commissionPaise));
      for (final rows in all.groups.values) {
        expect(rows.fold<int>(0, (n, r) => n + r.gmvPaise), all.now.gmvPaise);
      }
      int sum(AnalyticsMetric m) => all.points[m]!.fold<int>(0, (n, p) => n + p.value);
      expect(sum(AnalyticsMetric.guests), all.now.guests);
      expect(sum(AnalyticsMetric.newCustomers), all.now.newCustomers);
      expect(all.weekdays.fold<int>(0, (a, n) => a + n), all.now.guests);
      expect(all.now.newCustomers, lessThanOrEqualTo(all.now.customers));

      var cities = 0;
      for (final x in b.db.cities.all) {
        cities += (await get(city: x.id)).now.bookings;
      }
      expect(cities, all.now.bookings);
      expect((await get(text: 'zzzz')).now.bookings, 0);
      // The stretch before is the same length and ends the day before.
      final before = (await repo().analytics(AnalyticsQuery(from: from.subtract(const Duration(days: 60)), to: from.subtract(const Duration(days: 1))))).valueOrNull!;
      expect(all.before.gmvPaise, before.now.gmvPaise);
    });
  });

  testWidgets('Admin: add an area, then its first quest is offered', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: const Size(430, 1600));
    await h.visit(Routes.adminQuests);
    await _settle(tester, 2);
    await tester.tap(find.text('Add an area'));
    await _settle(tester);
    await tester.enterText(_field('Area name'), 'Kala Ghoda Lanes');
    await tester.tap(find.text('Save area'));
    await _settle(tester);
    expect(find.textContaining('Enter the latitude'), findsOneWidget);
    await tester.enterText(_field('Latitude'), '28.6');
    await tester.enterText(_field('Longitude'), '77.2');
    await tester.tap(find.text('Save area'));
    await _settle(tester);
    expect(find.textContaining('off the Mumbai map'), findsOneWidget);
    await tester.enterText(_field('Latitude'), '18.93');
    await tester.enterText(_field('Longitude'), '72.835');
    await tester.tap(find.text('Save area'));
    await _settle(tester, 2);
    expect(find.text('Kala Ghoda Lanes'), findsOneWidget);
    expect(find.text('Add a quest'), findsOneWidget);
    expect(find.text('Edit area'), findsOneWidget);
    await _settle(tester, 5);
  });

  testWidgets('Admin: a promo code is deleted after asking', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: const Size(430, 4000));
    await h.visit(Routes.adminPromos);
    await _settle(tester, 2);
    final bin = find.byWidgetPredicate((w) => w is AppIconButton && w.label.startsWith('Delete '));
    final label = tester.widget<AppIconButton>(bin.first).label;
    final code = label.substring('Delete '.length);
    await tester.tap(bin.first);
    await _settle(tester);
    expect(find.text('Delete $code?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await _settle(tester);
    expect(h.backend.db.promoCodes.firstWhere((p) => p.code == code)!.deletedAt, isNull);
    await tester.tap(bin.first);
    await _settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Delete'));
    await _settle(tester, 6);
    expect(find.byWidgetPredicate((w) => w is AppIconButton && w.label == label), findsNothing);
  });

  testWidgets('Analytics: chart, ranking and dates change on tap', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.asha, size: const Size(430, 4200));
    await h.visit(Routes.adminAnalytics);
    await _settle(tester, 2);
    expect(find.text('GMV per day'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppChip, 'New customers'));
    await _settle(tester);
    expect(find.text('New customers per day'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppChip, 'Mumbai'));
    await _settle(tester);
    expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Mumbai')).selected, isTrue);
    await tester.tap(find.widgetWithText(AppChip, 'Hosts'));
    await _settle(tester);
    expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Hosts')).selected, isTrue);
    await tester.tap(find.widgetWithText(AppChip, 'Year'));
    await _settle(tester);
    expect(find.text('New customers per month'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await _settle(tester);
    expect(find.text('No bookings in these dates.'), findsOneWidget);
  });

  testWidgets('All buttons are the same height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[for (final v in AppButtonVariant.values) AppButton(label: v.name, variant: v, expand: false, onPressed: () {})],
          ),
        ),
      ),
    );
    final faces = <double>{
      for (final v in AppButtonVariant.values)
        tester
            .getSize(find.descendant(of: find.widgetWithText(AppButton, v.name), matching: find.byType(DecoratedBox)).first)
            .height,
    };
    expect(faces, hasLength(1), reason: '$faces');
  });
}
