import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/core/sounds.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/experience_repository.dart';
import 'package:elsewhrr/domain/discovery/mood.dart';
import 'package:elsewhrr/domain/discovery/quick_filter.dart';
import 'package:elsewhrr/domain/discovery/rain_plan.dart';
import 'package:elsewhrr/domain/discovery/ranking.dart';
import 'package:elsewhrr/domain/discovery/wrapped_window.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';
import 'package:elsewhrr/domain/hosts/onboarding_steps.dart';
import 'package:elsewhrr/features/common/customer_providers.dart';
import 'package:elsewhrr/features/common/travel.dart';
import 'package:elsewhrr/features/discover/before_you_book.dart';
import 'package:elsewhrr/features/discover/discover_tile.dart';
import 'package:elsewhrr/features/discover/meeting_map.dart';
import 'package:elsewhrr/features/discover/see_all_screen.dart';
import 'package:elsewhrr/features/discover/this_weekend.dart';
import 'package:elsewhrr/features/discover/weekend_deck.dart';
import 'package:elsewhrr/theme/theme.dart';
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

    test('the paid card is labelled, never repeats the page and follows the filters', () async {
      final r = DiscoverRequest(rail: DiscoverRail.forYou, cityId: mumbai);
      final page = ok(await repo.discover(r));
      expect(page.sponsored!.label, 'Sponsored');
      expect(page.items.map((i) => i.card.experience.id), isNot(contains(page.sponsored!.item.card.experience.id)));
      final cheap = ok(await repo.discover(DiscoverRequest(rail: DiscoverRail.forYou, cityId: mumbai, filters: const ExperienceQuery(maxPricePaise: 50000))));
      expect(cheap.items, isNotEmpty);
      expect(cheap.sponsored, isNull);
      final trending = ok(await repo.discover(DiscoverRequest(rail: DiscoverRail.trending, cityId: mumbai)));
      expect(trending.sponsored, isNull);
    });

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

    testWidgets('Home links to the ranked list, the Passport area and the mystery', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 3200));
      for (final (text, screen) in <(Finder, String)>[
        (find.textContaining(' of 10 done'), '/see-all/quest'),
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

    testWidgets('This weekend is a list first; the quick filters narrow it', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000));
      await h.visit(Routes.explore);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.tap(find.text(text));
        await settle();
      }

      List<DiscoverItem> shown() => tester.widgetList<DiscoverTile>(find.byType(DiscoverTile)).map((t) => t.item).toList();
      DateTime start(DiscoverItem i) => i.card.nextSlot!.slot.startsAt;

      await settle();
      final now = h.backend.now;
      expect(find.text('This weekend'), findsOneWidget);
      expect(find.byType(WeekendDeck), findsNothing);
      expect(shown().length, ThisWeekend.short);
      expect(shown().every((i) => const <String>{'Fri', 'Sat', 'Sun'}.contains(start(i).weekdayName)), isTrue);
      await tester.tap(find.textContaining(RegExp('^Show (all|more)')));
      await settle();
      expect(shown().length, greaterThan(ThisWeekend.short));
      expect(shown().any((i) => i.card.experience.isMystery), isFalse);

      await tap('Tomorrow');
      expect(shown(), isNotEmpty);
      expect(shown().every((i) => start(i).isSameIstDay(now.add(const Duration(days: 1)))), isTrue);
      await tap('Today');
      expect(shown().every((i) => start(i).isSameIstDay(now) && start(i).isAfter(now)), isTrue);
      await tester.tap(find.text('Today').last);
      await settle();
      expect(find.text('This weekend'), findsOneWidget, reason: 'a second tap takes the filter off');

      // Every quick filter finds something this weekend.
      bool fits(QuickFilter f, DiscoverItem i) {
        final e = i.card.experience;
        return f.matches(
          categoryId: e.categoryId,
          tags: e.tags,
          maxGroupSize: e.maxGroupSize,
          minAge: e.minAge,
          isEasy: e.difficulty == DifficultyLevel.easy,
          beginnerFriendly: e.beginnerFriendly,
          isTrending: true,
        );
      }

      for (final f in QuickFilter.values) {
        await tap(f.label);
        expect(shown(), isNotEmpty, reason: f.label);
        expect(shown().every((i) => fits(f, i)), isTrue, reason: f.label);
        await tap(f.label);
      }
      AppChip chip(String label) => tester.widget<AppChip>(find.widgetWithText(AppChip, label));
      await tap('Indoor');
      await tap('Outdoor');
      expect(chip('Indoor').selected, isFalse, reason: 'nothing is both');
      await tap('Outdoor');

      // Selected filters come first, in view, and go back when taken off.
      List<String> labels() =>
          tester.widgetList<AppChip>(find.descendant(of: find.byType(FilterChipRow), matching: find.byType(AppChip))).map((c) => c.label).toList();
      final usual = labels();
      await tap('Trending now');
      await tap('Family friendly');
      expect(labels().take(3), <String>['Family friendly', 'Trending now', 'Today']);
      expect(tester.getTopLeft(find.widgetWithText(AppChip, 'Family friendly')).dx, AppSpacing.page);
      await tap('Family friendly');
      await tap('Trending now');
      expect(labels(), usual);
      await tap('Offers');
      expect(shown(), isNotEmpty);
      for (final i in shown()) {
        final tile = find.byWidgetPredicate((w) => w is DiscoverTile && w.item.card.experience.id == i.card.experience.id);
        final offer = '${i.card.percentOff}% off';
        expect(find.descendant(of: tile, matching: find.byWidgetPredicate((w) => w is OfferTag && '${w.percentOff}% off' == offer)), findsOneWidget);
        // The offer doesn't take the reason's place.
        if (i.reason case final r?) expect(find.descendant(of: tile, matching: find.text(r)), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('${RegExp.escape(i.card.experience.title)}.*$offer', dotAll: true)), findsWidgets);
      }
      await tester.tap(find.widgetWithText(AppChip, 'Offers'));
      await settle();
      expect(find.text('This weekend'), findsOneWidget);
      await tap('Under ₹1,000');
      expect(shown(), isNotEmpty);
      expect(shown().every((i) => i.card.pricePaise <= 100000), isTrue);
      await tap('Under ₹1,000');

      // The price slider, then clearing it.
      await tap('Price');
      tester.widget<RangeSlider>(find.byType(RangeSlider)).onChanged!(const RangeValues(1000, 2000));
      await tester.pump();
      expect(find.text('₹1,000 to ₹2,000'), findsOneWidget);
      await tap('Show results');
      expect(shown(), isNotEmpty);
      expect(shown().every((i) => i.card.pricePaise >= 100000 && i.card.pricePaise <= 200000), isTrue);
      await tap('₹1,000 to ₹2,000');
      await tap('Clear');
      expect(chip('Price').selected, isFalse);

      // A day from the calendar, then any date again.
      final day = now.add(const Duration(days: 4));
      await tap('Date');
      if (day.ist.month != now.ist.month) {
        await tester.tap(find.byTooltip('Next month'));
        await settle();
      }
      await tester.tap(find.descendant(of: find.byType(CalendarDatePicker), matching: find.text('${day.ist.day}')));
      await settle();
      expect(shown(), isNotEmpty);
      expect(shown().every((i) => start(i).isSameIstDay(day)), isTrue);
      expect(find.text(day.dayMonth), findsWidgets);
      await tester.tap(find.widgetWithText(AppChip, day.dayMonth));
      await settle();
      await tap('Any date');
      expect(find.text('This weekend'), findsOneWidget);

      // Cards leave the time and the tax note to the Experience screen.
      Finder inTiles(Pattern p) => find.descendant(of: find.byType(DiscoverTile), matching: find.textContaining(p));
      expect(inTiles(RegExp(r'\d:\d\d')), findsNothing);
      expect(inTiles('taxes'), findsNothing);
      expect(inTiles('onwards'), findsNWidgets(shown().length));

      // Distances are off.
      expect(find.text('Near me'), findsNothing);
      expect(find.text('Use my location'), findsNothing);
      expect(find.textContaining(' km'), findsNothing);
    });

    testWidgets('Near me sorts by distance, when distances are on', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000), distances: true);
      await h.visit(Routes.explore);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.tap(find.text(text));
        await settle();
      }

      List<DiscoverItem> shown() => tester.widgetList<DiscoverTile>(find.byType(DiscoverTile)).map((t) => t.item).toList();
      await settle();
      expect(find.textContaining(' km'), findsNothing, reason: 'location is only asked for on tap');
      await tap('Near me');
      final km = shown().map((i) => i.distanceKm!).toList();
      expect(km, isNotEmpty);
      expect(km, orderedEquals(km.toList()..sort()));
    });

    testWidgets('distances come from where the person is, once they share it', (tester) async {
      final h = await AppHarness.pump(tester, size: const Size(390, 4000), distances: true);
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      await h.visit(Routes.explore);
      await settle();
      final tiles = find.byType(DiscoverTile);
      Finder inTiles(Pattern p) => find.descendant(of: tiles, matching: find.textContaining(p));
      final distance = RegExp(r'^(Under 1|[\d.]+) km away · ~.+ (by train|by road|on foot)$');
      ProviderContainer scope() => ProviderScope.containerOf(tester.element(tiles.first));
      expect(scope().read(sharedPositionProvider), isNull, reason: 'never asked for by itself');
      expect(inTiles(RegExp('station')), findsNothing, reason: 'cards leave stations to the Experience screen');

      await tester.tap(find.text('Use my location'));
      await settle();
      expect(inTiles(distance), findsNWidgets(ThisWeekend.short));

      // The next time the app opens, it's fetched without asking again.
      scope().invalidate(sharedPositionProvider);
      await settle();
      expect(inTiles(distance), findsNWidgets(ThisWeekend.short));

      await tester.tap(find.text('Turn off'));
      await settle();
      expect(scope().read(sharedPositionProvider), isNull);
      expect(inTiles(' km away'), findsNothing);
    });

    testWidgets('the Experience screen gives the distance and the rain plan; the mystery gives nothing away', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000), distances: true);
      Future<void> open(String slug) async {
        await h.visit(Routes.experience(slug));
        await tester.pump(const Duration(seconds: 2));
      }

      await open('kalavantin-sunrise-trek');
      await tester.tap(find.text('See how far it is from you'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining(RegExp(r'^\d+ km away · ~.+ by (train|road)$')), findsOneWidget);
      expect(find.text('MONSOON PLAN'), findsOneWidget);
      expect(find.text('Your host moves the date'), findsOneWidget);
      await open('pottery-wheel-bandra');
      expect(find.text('If it rains'), findsNothing);
      await open('mystery-saturday-south-bombay');
      expect(find.textContaining(' km away'), findsNothing);
      expect(find.text('Revealed 24 hours before'), findsOneWidget);
      expect(find.text('Open maps'), findsNothing);
      expect(find.byType(MeetingMap), findsNothing);
    });

    testWidgets('what to know before booking is in one block, above the dates and the host', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000));
      await h.visit(Routes.experience('kalavantin-sunrise-trek'));
      await tester.pump(const Duration(seconds: 2));
      final block = find.byType(BeforeYouBook);
      expect(find.descendant(of: block, matching: find.byType(MeetingMap)), findsOneWidget);
      for (final text in <String>['Meeting point', 'What’s included', 'What to bring', '14 and over', 'If it rains', 'Cancellation', 'Open maps']) {
        expect(
          find.descendant(of: block, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
        expect(find.text(text), findsOneWidget, reason: '$text is not repeated');
      }
      expect(find.descendant(of: block, matching: find.textContaining('walk from Panvel station')), findsOneWidget);
      expect(tester.getTopLeft(block).dy, lessThan(tester.getTopLeft(find.text('Your host and safety')).dy));
    });

    testWidgets('safety shows only checks the host has passed, and their notes', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 4000));
      final db = h.backend.db;
      final e = db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
      Future<void> open() async {
        await h.visit(Routes.explore);
        await h.visit(Routes.experience(e.slug));
        await tester.pump(const Duration(seconds: 2));
      }

      await open();
      expect(find.text('ID checked by our team'), findsOneWidget);
      expect(find.text('Someone from our team joined a trial visit'), findsOneWidget);
      expect(find.text('For women and solo guests'), findsOneWidget);
      final host = db.hosts.require(e.hostId);
      db.hosts.put(host.copyWith(onboardingSteps: <String, bool>{...host.onboardingSteps, OnboardingSteps.trialVisit: false}));
      await open();
      expect(find.text('ID checked by our team'), findsOneWidget);
      expect(find.text('Someone from our team joined a trial visit'), findsNothing);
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

    testWidgets('a visitor sees what’s popular', (tester) async {
      final h = await AppHarness.pump(tester, size: const Size(390, 3200));
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Popular in Mumbai'), findsOneWidget);
      expect(find.text('Picked for you'), findsNothing);
      expect(find.textContaining('WRAPPED'), findsNothing);
    });

    testWidgets('moods filter the deck; skip, swipe, undo, save and the end card', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1200));
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      Future<void> settle() async {
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      await tester.tap(find.text('Swipe'));
      await settle();
      final feed = tester.widget<WeekendDeck>(find.byType(WeekendDeck)).cards.requireValue;
      await tester.ensureVisible(find.text('Low-key'));
      await settle();
      await tester.tap(find.text('Low-key'));
      await settle();
      final lowKey = <WeekendCardVm>[
        for (final c in feed)
          if (Mood.lowKey.matches(
            categoryId: c.card.experience.categoryId,
            tags: c.card.experience.tags,
            goodForSolo: c.card.experience.goodForSolo,
            pricePaise: c.card.pricePaise,
          ))
            c,
      ];
      expect(lowKey.length, inInclusiveRange(2, WeekendDeck.maxCards));
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);
      expect(find.text(lowKey.first.card.experience.title), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Skip'));
      await settle();
      expect(find.text('2 of ${lowKey.length}'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle();
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);

      final first = lowKey.first.card.experience;
      final deck = find.descendant(of: find.byType(WeekendDeck), matching: find.text(first.title)).last;
      bool saved() => h.backend.wishlistIds().contains(first.id);
      if (saved()) {
        await tester.tap(find.bySemanticsLabel('Remove from wishlist'));
        await settle();
        expect(find.text('1 of ${lowKey.length}'), findsOneWidget, reason: 'removing keeps the card');
      }
      expect(saved(), isFalse);

      // A small drag springs back and does nothing.
      await tester.timedDrag(deck, const Offset(60, 0), const Duration(milliseconds: 600));
      await settle();
      await settle();
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);
      expect(saved(), isFalse);

      // Left skips, right saves, and undo takes the save back.
      await tester.timedDrag(deck, const Offset(-200, 0), const Duration(milliseconds: 600));
      await settle();
      expect(find.text('2 of ${lowKey.length}'), findsOneWidget);
      expect(saved(), isFalse);
      await tester.tap(find.text('Undo'));
      await settle();
      await tester.timedDrag(deck, const Offset(200, 0), const Duration(milliseconds: 600));
      await settle();
      await settle();
      expect(find.text('2 of ${lowKey.length}'), findsOneWidget);
      expect(saved(), isTrue);
      await tester.tap(find.text('Undo'));
      await settle();
      await settle();
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);
      expect(saved(), isFalse);

      // The heart throws it right too, with its sound, and a flick is enough.
      final played = <String>[];
      Sounds.output = played.add;
      addTearDown(() => Sounds.output = null);
      await tester.tap(find.bySemanticsLabel('Save to wishlist'));
      await settle();
      await settle();
      expect(saved(), isTrue);
      expect(find.text('2 of ${lowKey.length}'), findsOneWidget);
      expect(played, <String>[Sounds.heart]);
      await tester.tap(find.text('Undo'));
      await settle();
      expect(played, hasLength(1), reason: 'removing is quiet');
      await tester.fling(deck, const Offset(-90, 0), 1500);
      await settle();
      expect(find.text('2 of ${lowKey.length}'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle();

      for (var i = 0; i < lowKey.length; i++) {
        await tester.tap(find.bySemanticsLabel('Skip'));
        await settle();
      }
      expect(find.text('See the whole weekend'), findsOneWidget);
      await tester.tap(find.text('Start again'));
      await settle();
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('swipe shares the day and price with the list, and remembers skips', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1200));
      final repo = MockExperienceRepository(h.backend, MockFunctions(h.backend));
      Future<Set<String>> skips() async => (await tester.runAsync(repo.skips))!.fold((v) => v, (f) => throw f);
      Future<void> settle() async {
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text).first);
        await settle();
        await tester.tap(find.text(text).first);
        await settle();
      }

      WeekendDeck deck() => tester.widget<WeekendDeck>(find.byType(WeekendDeck));
      List<WeekendCardVm> cards() => deck().cards.requireValue;
      List<String> inMood(Mood m) => <String>[
        for (final c in cards())
          if (m.matches(
            categoryId: c.card.experience.categoryId,
            tags: c.card.experience.tags,
            goodForSolo: c.card.experience.goodForSolo,
            pricePaise: c.card.pricePaise,
          ))
            c.card.experience.id,
      ];
      await h.visit(Routes.explore);
      await settle();

      // Picked in the list, kept in the swipe view; other filters aren't.
      await tap('Tomorrow');
      await tap('Under ₹1,000');
      await tap('Offers');
      await tap('Swipe');
      expect(find.text('Offers'), findsNothing);
      expect(cards(), isNotEmpty);
      expect(cards().any((c) => c.card.percentOff == null), isTrue, reason: 'Offers stays with the list');
      final tomorrow = h.backend.now.add(const Duration(days: 1));
      for (final c in cards()) {
        expect(c.card.nextSlot!.slot.startsAt.isSameIstDay(tomorrow), isTrue);
        expect(c.card.pricePaise, lessThanOrEqualTo(100000));
      }

      // And back: cleared in one, cleared in the other.
      await tap('Under ₹1,000');
      await tap('Clear');
      expect(cards().any((c) => c.card.pricePaise > 100000), isTrue);
      await tap('List');
      expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Under ₹1,000')).selected, isFalse);
      expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Tomorrow')).selected, isTrue);
      await tester.tap(find.widgetWithText(AppChip, 'Tomorrow'));
      await settle();
      await tap('Swipe');
      expect(find.text('This weekend'), findsOneWidget);

      // A skip is remembered, and Undo forgets it.
      await tap('Low-key');
      final all = inMood(Mood.lowKey);
      expect(all.length, inInclusiveRange(2, WeekendDeck.maxCards));
      await tester.tap(find.bySemanticsLabel('Skip'));
      await settle();
      expect(await skips(), <String>{all.first});
      await tap('Undo');
      expect(await skips(), isEmpty);
      await tester.tap(find.bySemanticsLabel('Skip'));
      await settle();
      await tap('List');
      await tap('Swipe');
      await tap('Low-key');
      expect(find.text('1 of ${all.length - 1}'), findsOneWidget);

      // Nothing left: say so, and offer them again.
      for (var i = 1; i < all.length; i++) {
        await tester.tap(find.bySemanticsLabel('Skip'));
        await settle();
      }
      expect(await skips(), all.toSet());
      await tap('Low-key');
      expect(find.text('You’ve seen them all'), findsOneWidget);
      await tap('Show them again');
      expect(find.text('1 of ${all.length}'), findsOneWidget);
      expect(await skips(), isEmpty);

      // They run out after two weeks.
      await tester.runAsync(() => repo.setSkipped(all.toSet(), skipped: true));
      h.backend.db.meta['swipe_skips:${SeedIds.rohan}'] = <String, String>{
        all.first: h.backend.now.subtract(skipLasts).toIso8601String(),
        all.last: h.backend.now.subtract(const Duration(days: 13)).toIso8601String(),
      };
      expect(await skips(), <String>{all.last});
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('See all puts the paid card third and loads more on scroll', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1400));
      await h.visit(Routes.seeAll('forYou'));
      await tester.pump(const Duration(seconds: 2));
      final tiles = tester.widgetList<DiscoverTile>(find.byType(DiscoverTile, skipOffstage: false)).toList();
      expect(tiles.indexWhere((t) => t.sponsoredLabel != null), 2);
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
