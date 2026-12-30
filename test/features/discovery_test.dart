import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/experience_repository.dart';
import 'package:elsewhrr/domain/discovery/rain_plan.dart';
import 'package:elsewhrr/domain/discovery/ranking.dart';
import 'package:elsewhrr/domain/discovery/wrapped_window.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';
import 'package:elsewhrr/domain/hosts/onboarding_steps.dart';
import 'package:elsewhrr/features/common/customer_providers.dart';
import 'package:elsewhrr/features/discover/before_you_book.dart';
import 'package:elsewhrr/features/discover/discover_tile.dart';
import 'package:elsewhrr/features/discover/meeting_map.dart';
import 'package:elsewhrr/features/discover/night_sky.dart';
import 'package:elsewhrr/features/discover/search_results_screen.dart';
import 'package:elsewhrr/features/discover/see_all_screen.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

T ok<T>(AppResult<T> r) => r.fold((v) => v, (f) => throw f);

void main() {
  final mumbai = SeedIds.city('mumbai');

  group('discover()', () {
    late MockBackend b;
    late MockExperienceRepository repo;
    setUp(() async {
      (b, _, _) = await testBackend();
      await signIn(b, SeedIds.rohan);
      repo = MockExperienceRepository(b, MockFunctions(b));
    });

    Future<List<DiscoverPage>> walk(DiscoverRequest r) async {
      final pages = <DiscoverPage>[ok(await repo.discover(r))];
      while (pages.last.nextCursor != null) {
        pages.add(ok(await repo.discover(r, cursor: pages.last.nextCursor)));
      }
      return pages;
    }

    for (final sort in DiscoverSort.values) {
      test('${sort.name}: 20 at a time, every listing once', () async {
        final pages = await walk(DiscoverRequest(rail: DiscoverRail.forYou, cityId: mumbai, sort: sort, position: (19.0, 72.82)));
        final ids = <String>[for (final p in pages) ...p.items.map((i) => i.card.experience.id)];
        expect(pages.length, 2);
        expect(pages.first.items.length, 20);
        expect(ids.toSet().length, ids.length);
        expect(ids.toSet(), b.visibleExperiences(cityId: mumbai).map((e) => e.id).toSet());
        final items = <DiscoverItem>[for (final p in pages) ...p.items];
        for (var i = 1; i < items.length; i++) {
          if (sort == DiscoverSort.price) expect(items[i].card.pricePaise, greaterThanOrEqualTo(items[i - 1].card.pricePaise));
          // The mystery comes last, with no distance to give it away.
          if (sort == DiscoverSort.nearest) expect(items[i].distanceKm ?? double.infinity, greaterThanOrEqualTo(items[i - 1].distanceKm!));
          if (sort == DiscoverSort.rating) expect(items[i].card.experience.ratingAvg, lessThanOrEqualTo(items[i - 1].card.experience.ratingAvg));
        }
      });
    }

    test('place filters: neighbourhood, near a station, never the mystery', () async {
      Future<List<Experience>> find(ExperienceQuery q) async => <Experience>[for (final c in ok(await repo.search(q.copyWith(cityId: mumbai)))) c.experience];
      final all = await find(const ExperienceQuery());
      expect(all.any((e) => e.isMystery), isTrue);
      final hood = all.firstWhere((e) => e.slug == 'koli-village-sunrise-walk').neighbourhoodId!;
      final worli = await find(ExperienceQuery(neighbourhoodIds: <String>{hood}));
      expect(worli, isNotEmpty);
      expect(worli.every((e) => e.neighbourhoodId == hood), isTrue);
      final near = (await find(const ExperienceQuery(nearStation: true))).map((e) => e.slug).toSet();
      expect(near, containsAll(<String>['kalavantin-sunrise-trek', 'waterfall-rappel-karjat', 'dharavi-makers-tour']));
      expect(near, isNot(anyOf(contains('mystery-saturday-south-bombay'), contains('koli-village-sunrise-walk'), contains('karnala-fort-trek'))));
      expect(const ExperienceQuery(nearStation: true, neighbourhoodIds: <String>{'x'}).activeFilterCount, 2);
    });

    test('every live outdoor listing says what happens if it rains', () {
      for (final e in b.visibleExperiences(cityId: mumbai)) {
        expect(RainPlan.isMissing(e.categoryId, e.rainPlan), isFalse, reason: e.slug);
      }
    });

    test('an area’s list has only bookable quests that aren’t done', () async {
      final nudge = ok(await repo.homeFeed(mumbai)).areaNudge!;
      final area = b.db.areas.firstWhere((a) => a.slug == nudge.slug)!;
      final done = <String>{for (final c in b.db.userAreaQuestCompletions.where((c) => c.userId == SeedIds.rohan)) c.questId};
      final open = <String>{
        for (final q in b.db.areaQuests.where((q) => q.areaId == area.id && q.experienceId != null && !done.contains(q.id))) q.experienceId!,
      };
      final page = ok(await repo.discover(DiscoverRequest(rail: DiscoverRail.quest, cityId: mumbai, areaSlug: nudge.slug)));
      expect(page.items, isNotEmpty);
      expect(page.items.length, nudge.listings);
      expect(open, containsAll(page.items.map((i) => i.card.experience.id)));
    });

    test('hosts don’t see their own listings', () async {
      await signIn(b, SeedIds.ravi);
      final pages = await walk(DiscoverRequest(rail: DiscoverRail.forYou, cityId: mumbai));
      final mine = b.myHost!.id;
      expect(<String>[for (final p in pages) ...p.items.map((i) => i.card.experience.hostId)], isNot(contains(mine)));
    });

    test('turning personalised suggestions off removes personal reasons', () async {
      expect(ok(await repo.homeFeed(mumbai)).personalised, isTrue);
      b.db.consents.put(Consent(userId: SeedIds.rohan, key: 'personalised_recommendations', granted: false, updatedAt: b.clock.now()));
      final feed = ok(await repo.homeFeed(mumbai));
      expect(feed.personalised, isFalse);
      expect(feed.picked.map((i) => i.reason), isNot(anyOf(contains('Matches your interests'), contains('Because you liked similar trips'))));
    });

    test('the weekend names only friends who share their trips', () async {
      final feed = ok(await repo.homeFeed(mumbai));
      final named = <String>{for (final w in feed.weekend) ...w.going.friends};
      final friends = <String>{
        for (final f in b.db.friendships.all)
          if (f.userA == SeedIds.rohan) b.displayName(f.userB) else if (f.userB == SeedIds.rohan) b.displayName(f.userA),
      };
      expect(named, isNotEmpty);
      expect(friends, containsAll(named));
      for (final p in b.db.profiles.all.toList()) {
        b.db.profiles.put(p.copyWith(friendsCanSeeTrips: false));
      }
      expect(<String>[for (final w in ok(await repo.homeFeed(mumbai)).weekend) ...w.going.friends], isEmpty);
    });

    test('the month is wrapped up in its last 3 days and the 3 after', () async {
      expect(WrappedWindow.monthFor(fromIst(2025, 12, 28, 23)), isNull);
      expect(WrappedWindow.monthFor(fromIst(2025, 12, 29)), fromIst(2025, 12, 1));
      expect(WrappedWindow.monthFor(fromIst(2026, 1, 3, 23)), fromIst(2025, 12, 1));
      expect(WrappedWindow.monthFor(fromIst(2026, 1, 4)), isNull);
      expect(ok(await repo.homeFeed(mumbai)).wrapped, isNull);
      final (jan, _, _) = await testBackend(at: fromIst(2026, 1, 2, 10));
      await signIn(jan, SeedIds.rohan);
      final w = ok(await MockExperienceRepository(jan, MockFunctions(jan)).homeFeed(mumbai)).wrapped!;
      expect(w.month, fromIst(2025, 12, 1));
      expect(w.trips, greaterThan(0));
    });

    test('a city without a mystery or areas has no cards for them', () async {
      final feed = ok(await repo.homeFeed(SeedIds.city('jaipur')));
      expect(feed.mystery, isNull);
      expect(feed.areaNudge, isNull);
    });
  });

  group('screens', () {
    testWidgets('Home says Mumbai from the first frame', (tester) async {
      final h = await AppHarness.pump(tester);
      h.router.go(Routes.explore);
      await tester.pump();
      expect(find.text('Mumbai'), findsOneWidget);
      expect(find.textContaining('Choose'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Mumbai'), findsOneWidget);
    });

    testWidgets('Explore appears in one go: offers never after the rails', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 6000));
      h.router.go(Routes.explore);
      var sawRails = false;
      for (var i = 0; i < 40 && !sawRails; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        sawRails = find.text('All experiences').evaluate().isNotEmpty;
        if (sawRails) {
          expect(find.text('Offers for you'), findsOneWidget, reason: 'offers come with the rails');
          expect(find.text('Elsewhrr Originals'), findsOneWidget);
        }
      }
      expect(sawRails, isTrue);
    });

    testWidgets('Home links to the ranked list, the Passport area and the mystery', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 3200));
      for (final (text, screen) in <(Finder, String)>[
        (find.textContaining(RegExp(r' of \d+ done')), '/see-all/quest'),
        (find.text('MYSTERY SATURDAY'), '/mystery'),
        (find.text('LAST MINUTE'), Routes.deals),
      ]) {
        await h.visit(Routes.explore);
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(text.first);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(h.router.state.uri.path, screen);
      }
    });

    testWidgets('the mystery page is called Mystery Saturday and shares the night sky of its Home card', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(320, 690), textScale: 1.3);
      await h.visit(Routes.mystery);
      await tester.pump(const Duration(seconds: 2));
      expect(find.bySemanticsLabel('Mystery Saturday'), findsOneWidget);
      expect(find.textContaining('Mystery trip'), findsNothing);
      expect(find.byWidgetPredicate((w) => w is NightSky && w.page), findsOneWidget);
      expect(find.text('Book blind'), findsOneWidget);
    });

    testWidgets('the Experience screen gives the distance and the rain plan; the mystery gives nothing away', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 9000), distances: true);
      Future<void> open(String slug) async {
        await h.visit(Routes.experience(slug));
        await tester.pump(const Duration(seconds: 2));
      }

      await open('kalavantin-sunrise-trek');
      await tester.tap(find.text('See how far it is from you'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining(RegExp(r'^\d+ km away · ~.+ by (train|road)$')), findsOneWidget);
      expect(find.textContaining('Your host moves the date'), findsOneWidget);
      await open('pottery-wheel-bandra');
      expect(find.text('If it rains'), findsNothing);
      await open('mystery-saturday-south-bombay');
      expect(find.textContaining(' km away'), findsNothing);
      expect(find.text('Revealed 24 hours before'), findsOneWidget);
      expect(find.text('Open maps'), findsNothing);
      expect(find.byType(MeetingMap), findsNothing);
    });

    testWidgets('the Experience screen runs in the reference order, and a picked date books', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 9000));
      await h.visit(Routes.experience('kalavantin-sunrise-trek'));
      await tester.pump(const Duration(seconds: 2));
      double y(String text) => tester.getTopLeft(find.text(text).first).dy;
      final order = <String>['What you’ll do', 'Upcoming availability', 'Where we’ll meet', 'About me', 'Things to know', 'Report this listing'];
      for (var i = 1; i < order.length; i++) {
        expect(y(order[i - 1]), lessThan(y(order[i])), reason: '${order[i - 1]} before ${order[i]}');
      }
      final things = find.byType(ThingsToKnow);
      for (final text in <String>['Guest requirements', 'Activity level', 'What to bring', 'If it rains', 'Accessibility', 'Cancellation policy']) {
        expect(
          find.descendant(of: things, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      expect(find.textContaining('Guests aged 14 and over'), findsOneWidget);
      expect(find.byType(MeetingMap), findsOneWidget);
      expect(find.text('Check dates'), findsOneWidget);
      final firstSession = find.descendant(of: find.byType(SingleChildScrollView), matching: find.textContaining(' – ')).first;
      await tester.tap(firstSession);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('Book · ₹'), findsOneWidget);
    });

    testWidgets('safety shows only checks the host has passed, and their notes', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 9000));
      final db = h.backend.db;
      final e = db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
      Future<void> open() async {
        await h.visit(Routes.explore);
        await h.visit(Routes.experience(e.slug));
        await tester.pump(const Duration(seconds: 2));
      }

      await open();
      expect(find.text('Verified host'), findsOneWidget);
      expect(find.text('Someone from our team joined a trial visit.'), findsOneWidget);
      expect(find.text('For women and solo guests'), findsOneWidget);
      final host = db.hosts.require(e.hostId);
      db.hosts.put(host.copyWith(onboardingSteps: <String, bool>{...host.onboardingSteps, OnboardingSteps.trialVisit: false}));
      await open();
      expect(find.text('Verified host'), findsOneWidget);
      expect(find.text('Someone from our team joined a trial visit.'), findsNothing);
    });

    testWidgets('cards mention rain in the monsoon only', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000));
      final rain = find.descendant(of: find.byType(DiscoverTile), matching: find.text('Goes ahead in the rain'));
      await h.visit(Routes.seeAll('forYou'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(DiscoverTile), findsWidgets);
      expect(rain, findsNothing);
      (h.backend.clock as TimeTravel).setTo(fromIst(2026, 7, 10, 10));
      h.backend.db.notify(<String>{'clock'});
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(rain, findsWidgets);
    });

    testWidgets('Wrapped is on Home only around the end of the month', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000));
      turnOnGames(h.backend, <LaterGame>[LaterGame.wrapped]);
      Future<void> open() async {
        await h.visit(Routes.explore);
        await tester.pump(const Duration(seconds: 2));
      }

      await open();
      expect(find.textContaining('WRAPPED'), findsNothing);
      (h.backend.clock as TimeTravel).setTo(fromIst(2025, 12, 2, 10));
      await h.visit(Routes.trips);
      ProviderScope.containerOf(tester.element(find.byType(AppScaffold).last)).invalidate(homeFeedProvider);
      await open();
      await tester.ensureVisible(find.textContaining('WRAPPED'));
      await tester.tap(find.textContaining('WRAPPED'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(h.router.state.uri.path, Routes.passport);
    });

    testWidgets('rows run For you, Popular, All, Originals, with cards of one size and plain From prices', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 5000));
      await h.visit(Routes.explore);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      final tops = <double>[
        for (final row in <String>['For you', 'Popular experiences', 'All experiences', 'Elsewhrr Originals']) tester.getTopLeft(find.text(row)).dy,
      ];
      expect(tops, orderedEquals(<double>[...tops]..sort()));
      expect(find.text('Based on what you like'), findsOneWidget);
      final widths = <double>{for (final e in find.byType(ExperienceTicket).evaluate()) e.size!.width};
      expect(widths, hasLength(1));
      expect(widths.single, lessThan(390 / 2));
      expect(find.textContaining('From ₹', findRichText: true), findsWidgets);
      expect(find.textContaining('/ guest', findRichText: true), findsNothing);
    });

    testWidgets('For you starts from the interests picked at sign-up, above Recently viewed', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 5000));
      final db = h.backend.db;
      // As new as someone just out of profile setup: interests, no history.
      for (final w in db.wishlists.where((w) => w.userId == SeedIds.rohan).toList()) {
        db.wishlists.put(w.copyWith(createdAt: h.backend.now.subtract(const Duration(days: 400))));
      }
      for (final b in db.bookings.where((b) => b.userId == SeedIds.rohan).toList()) {
        db.bookings.put(b.copyWith(createdAt: h.backend.now.subtract(const Duration(days: 400))));
      }
      final treks = db.categories.firstWhere((c) => c.name == 'Treks')!;
      db.profiles.put(db.profiles.get(SeedIds.rohan)!.copyWith(interests: <String>[treks.id]));
      await h.visit(Routes.experience('pottery-wheel-bandra'));
      await tester.pump(const Duration(seconds: 2));
      await h.visit(Routes.explore);
      ProviderScope.containerOf(tester.element(find.byType(AppScaffold).last)).invalidate(homeFeedProvider);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      final first = tester.widgetList<ExperienceTicket>(find.byType(ExperienceTicket)).first;
      expect(first.heroScope, 'for-you');
      expect(first.vm.category.id, treks.id);
      expect(tester.getTopLeft(find.text('For you')).dy, lessThan(tester.getTopLeft(find.text('Recently viewed')).dy));
    });

    for (final scale in <double>[1, 1.3]) {
      testWidgets('cards are one height, however long the title, at $scale text', (tester) async {
        final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 5000), textScale: scale);
        await h.visit(Routes.explore);
        await tester.pump(const Duration(seconds: 1));
        final heights = <double>{for (final e in find.byType(ExperienceTicket).evaluate()) e.size!.height.roundToDouble()};
        expect(heights, hasLength(1));
      });
    }

    testWidgets('a card goes through three pictures by itself, and so does the experience', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
      await h.visit(Routes.explore);
      int shown(Finder reel) => tester.widget<ReelBars>(find.descendant(of: reel, matching: find.byType(ReelBars))).index;
      final card = find.byType(PhotoReel).first;
      expect(tester.widget<ReelBars>(find.descendant(of: card, matching: find.byType(ReelBars))).count, 3);
      final seen = <int>[shown(card)];
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (shown(card) != seen.last) seen.add(shown(card));
      }
      expect(seen.take(4), <int>[0, 1, 2, 0]);

      await h.visit(Routes.experience('koli-village-sunrise-walk'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.bySemanticsLabel(RegExp('^Photo 1 of 3')), findsOneWidget);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.bySemanticsLabel(RegExp('^Photo 2 of 3')), findsOneWidget);
    });

    testWidgets('with reduced motion the pictures stay still', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 8));
      expect(find.byType(PhotoReel), findsWidgets);
      expect(find.byType(ReelBars), findsNothing);
    });

    testWidgets('a visitor sees the day shortcuts and rows of experiences, and no price filters', (tester) async {
      final h = await AppHarness.pump(tester, size: const Size(390, 5000));
      await h.visit(Routes.explore);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('What’s the plan?'), findsOneWidget);
      expect(find.text('All experiences'), findsOneWidget);
      expect(find.text('Popular experiences'), findsOneWidget);
      expect(find.text('Elsewhrr Originals'), findsOneWidget);
      expect(find.text('For you'), findsNothing, reason: 'hidden until there are picks');
      for (final day in <String>['Today', 'Tomorrow', 'This weekend']) {
        expect(find.text(day), findsOneWidget);
      }
      for (final gone in <String>['Any price', 'Swipe', 'Happening today in Mumbai']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      expect(find.textContaining('WRAPPED'), findsNothing);
    });

    testWidgets('a listing looked at shows under Recently viewed, and the search carries on', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 5000));
      await h.visit(Routes.experience('pottery-wheel-bandra'));
      await tester.pump(const Duration(seconds: 2));
      await h.visit(Routes.search());
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('What or where?'), findsOneWidget);
      expect(find.text('Nearby'), findsOneWidget);
      await tester.tap(find.text('Mumbai').last);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('When?'), findsOneWidget);
      await tester.ensureVisible(find.text('Tomorrow'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Tomorrow'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Who?'), findsOneWidget);
      await tester.tap(find.text('Search').last);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(h.router.state.uri.path, Routes.searchResultsPath);
      expect(find.text('Experiences in Mumbai'), findsOneWidget);
      await h.visit(Routes.explore);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Continue your search'), findsOneWidget);
      expect(find.text('Recently viewed'), findsOneWidget);
    });

    testWidgets('results: every type the sheet offers has listings', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1600));
      await h.visit(Routes.searchResults(<String, String>{'city': mumbai, 'cityName': 'Mumbai'}));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.byType(ExperienceRow, skipOffstage: false), findsWidgets);
      await tester.tap(find.text('Type'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      final sheet = find.byType(FiltersSheet);
      final labels = tester.widgetList<AppChip>(find.descendant(of: sheet, matching: find.byType(AppChip))).map((c) => c.label).toList();
      expect(labels, isNotEmpty);
      for (final label in labels) {
        await tester.tap(find.descendant(of: sheet, matching: find.text(label)));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.textContaining(RegExp(r'^Show [1-9]\d* results?$')), findsOneWidget, reason: label);
        await tester.tap(find.descendant(of: sheet, matching: find.text(label)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(h.router.state.uri.path, Routes.searchResultsPath);
    });

    testWidgets('See all has no paid card and loads more on scroll', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1400));
      await h.visit(Routes.seeAll('forYou'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(DiscoverTile), findsWidgets);
      expect(find.text('Sponsored'), findsNothing);
      for (var i = 0; i < 40 && find.text('That’s everything for now').evaluate().isEmpty; i++) {
        await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -600));
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('That’s everything for now'), findsOneWidget);
    });

    testWidgets('Nearest asks where you are, then shows distances', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, distances: true);
      await h.visit(Routes.seeAll('forYou'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining(' km'), findsNothing);
      await tester.tap(find.text('Nearest'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.textContaining(' km'), findsWidgets);
      expect(find.byType(SeeAllScreen), findsOneWidget);
    });
  });
}
