import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/experience_repository.dart';
import 'package:elsewhrr/domain/discovery/mood.dart';
import 'package:elsewhrr/domain/discovery/ranking.dart';
import 'package:elsewhrr/features/discover/discover_tile.dart';
import 'package:elsewhrr/features/discover/see_all_screen.dart';
import 'package:elsewhrr/features/discover/weekend_deck.dart';
import 'package:flutter/material.dart';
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
          if (sort == DiscoverSort.nearest) expect(items[i].distanceKm, greaterThanOrEqualTo(items[i - 1].distanceKm!));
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

    test('a quest list leaves out what’s done', () async {
      final quest = SeedIds.quest('monsoon-trail');
      final done = b.db.userQuestProgress.get('${SeedIds.rohan}|$quest')!.completedExperienceIds;
      final page = ok(await repo.discover(DiscoverRequest(rail: DiscoverRail.quest, cityId: mumbai, questId: quest)));
      expect(page.items.length, 4 - done.length);
      expect(page.items.map((i) => i.card.experience.id).toSet().intersection(done.toSet()), isEmpty);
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
      expect(feed.budget, isNotEmpty);
      expect(feed.budget.every((i) => i.card.pricePaise < Mood.budgetPaise), isTrue);
    });

    test('a city without a mystery or quest has no cards for them', () async {
      final feed = ok(await repo.homeFeed(SeedIds.city('jaipur')));
      expect(feed.mystery, isNull);
      expect(feed.activeQuest, isNull);
    });
  });

  group('screens', () {
    testWidgets('Home links to the ranked list, the quest, the mystery and the story cards', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 3200));
      for (final (text, screen) in <(Finder, String)>[
        (find.textContaining('Mumbai Monsoon Trail ·'), '/see-all/quest'),
        (find.text('MYSTERY SATURDAY'), '/mystery'),
        (find.textContaining('WRAPPED'), Routes.storyCards),
        (find.text('See last-minute deals'), Routes.deals),
        (find.text('5 months'), Routes.levels),
      ]) {
        await h.visit(Routes.explore);
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(text.first);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(h.router.state.uri.path, screen);
      }
    });

    testWidgets('a visitor sees what’s popular', (tester) async {
      final h = await AppHarness.pump(tester, size: const Size(390, 3200));
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Popular in Mumbai'), findsOneWidget);
      expect(find.text('Picked for you'), findsNothing);
      expect(find.textContaining('WRAPPED'), findsNothing);
    });

    testWidgets('moods filter the deck; skip, swipe back, save and the end card', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1200));
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      Future<void> settle() async {
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      final feed = tester.widget<WeekendDeck>(find.byType(WeekendDeck)).cards;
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
      await tester.fling(find.byType(PageView), const Offset(250, 0), 900);
      await settle();
      expect(find.text('1 of ${lowKey.length}'), findsOneWidget);

      final id = lowKey.first.card.experience.id;
      final before = h.backend.wishlistIds().contains(id);
      await tester.tap(find.bySemanticsLabel(before ? 'Remove from wishlist' : 'Save to wishlist'));
      await settle();
      expect(h.backend.wishlistIds().contains(id), !before);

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

    testWidgets('See all puts the paid card third and loads more on scroll', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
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
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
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
