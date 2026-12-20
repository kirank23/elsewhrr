import 'package:flutter/foundation.dart' show setEquals;

import '../../core/result.dart';
import '../../domain/discovery/quick_filter.dart';
import '../../domain/discovery/ranking.dart';
import '../enums/enums.dart';
import '../models/models.dart';

enum ExperienceSort { recommended, soonest, priceLow, priceHigh, rating }

enum DealWindow { tonight, tomorrow, weekend }

/// Search and filter options.
class ExperienceQuery {
  const ExperienceQuery({
    this.cityId,
    this.text = '',
    this.categoryIds = const <String>{},
    this.minPricePaise,
    this.maxPricePaise,
    this.quick = const <QuickFilter>{},
    this.difficulties = const <DifficultyLevel>{},
    this.from,
    this.to,
    this.beginnerOnly = false,
    this.soloOnly = false,
    this.dealsOnly = false,
    this.tags = const <String>{},
    this.neighbourhoodIds = const <String>{},
    this.nearStation = false,
    this.sort = ExperienceSort.recommended,
  });

  final String? cityId;
  final String text;
  final Set<String> categoryIds;
  final int? minPricePaise;
  final int? maxPricePaise;

  /// Every one of these has to fit.
  final Set<QuickFilter> quick;
  final Set<DifficultyLevel> difficulties;
  final DateTime? from;
  final DateTime? to;
  final bool beginnerOnly;
  final bool soloOnly;
  final bool dealsOnly;

  /// What the host ticked under "Good for"; see `ListingTags`. All must fit.
  final Set<String> tags;
  final Set<String> neighbourhoodIds;

  /// The meeting point is a short walk from a railway station.
  final bool nearStation;
  final ExperienceSort sort;

  int get activeFilterCount =>
      (categoryIds.isNotEmpty ? 1 : 0) +
      (minPricePaise != null || maxPricePaise != null ? 1 : 0) +
      quick.length +
      (difficulties.isNotEmpty ? 1 : 0) +
      (from != null || to != null ? 1 : 0) +
      (beginnerOnly ? 1 : 0) +
      (soloOnly ? 1 : 0) +
      (dealsOnly ? 1 : 0) +
      tags.length +
      (neighbourhoodIds.isNotEmpty ? 1 : 0) +
      (nearStation ? 1 : 0);

  ExperienceQuery copyWith({
    String? cityId,
    String? text,
    Set<String>? categoryIds,
    int? Function()? minPricePaise,
    int? Function()? maxPricePaise,
    Set<QuickFilter>? quick,
    Set<DifficultyLevel>? difficulties,
    DateTime? Function()? from,
    DateTime? Function()? to,
    bool? beginnerOnly,
    bool? soloOnly,
    bool? dealsOnly,
    Set<String>? tags,
    Set<String>? neighbourhoodIds,
    bool? nearStation,
    ExperienceSort? sort,
  }) => ExperienceQuery(
    cityId: cityId ?? this.cityId,
    text: text ?? this.text,
    categoryIds: categoryIds ?? this.categoryIds,
    minPricePaise: minPricePaise != null ? minPricePaise() : this.minPricePaise,
    quick: quick ?? this.quick,
    maxPricePaise: maxPricePaise != null ? maxPricePaise() : this.maxPricePaise,
    difficulties: difficulties ?? this.difficulties,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    beginnerOnly: beginnerOnly ?? this.beginnerOnly,
    soloOnly: soloOnly ?? this.soloOnly,
    dealsOnly: dealsOnly ?? this.dealsOnly,
    tags: tags ?? this.tags,
    neighbourhoodIds: neighbourhoodIds ?? this.neighbourhoodIds,
    nearStation: nearStation ?? this.nearStation,
    sort: sort ?? this.sort,
  );

  ExperienceQuery cleared() => ExperienceQuery(cityId: cityId, text: text, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is ExperienceQuery &&
      other.cityId == cityId &&
      other.text == text &&
      setEquals(other.categoryIds, categoryIds) &&
      other.minPricePaise == minPricePaise &&
      other.maxPricePaise == maxPricePaise &&
      setEquals(other.quick, quick) &&
      setEquals(other.difficulties, difficulties) &&
      other.from == from &&
      other.to == to &&
      other.beginnerOnly == beginnerOnly &&
      other.soloOnly == soloOnly &&
      other.dealsOnly == dealsOnly &&
      setEquals(other.tags, tags) &&
      setEquals(other.neighbourhoodIds, neighbourhoodIds) &&
      other.nearStation == nearStation &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    cityId,
    text,
    Object.hashAllUnordered(categoryIds),
    minPricePaise,
    maxPricePaise,
    Object.hashAllUnordered(quick),
    Object.hashAllUnordered(difficulties),
    from,
    to,
    beginnerOnly,
    soloOnly,
    dealsOnly,
    Object.hashAllUnordered(tags),
    Object.hashAllUnordered(neighbourhoodIds),
    nearStation,
    sort,
  );
}

enum DiscoverSort { recommended, nearest, price, rating }

/// What a "See all" list asks `discover()` for.
class DiscoverRequest {
  const DiscoverRequest({
    required this.rail,
    required this.cityId,
    this.areaSlug,
    this.filters = const ExperienceQuery(),
    this.sort = DiscoverSort.recommended,
    this.position,
  });

  final DiscoverRail rail;
  final String cityId;

  /// Only for [DiscoverRail.quest]; null means every open area.
  final String? areaSlug;

  /// Text, sort and city are ignored here.
  final ExperienceQuery filters;
  final DiscoverSort sort;

  /// Where the person is, once they've shared it.
  final (double lat, double lng)? position;

  @override
  bool operator ==(Object other) =>
      other is DiscoverRequest &&
      other.rail == rail &&
      other.cityId == cityId &&
      other.areaSlug == areaSlug &&
      other.filters == filters &&
      other.sort == sort &&
      other.position == position;

  @override
  int get hashCode => Object.hash(rail, cityId, areaSlug, filters, sort, position);
}

/// A listing in a ranked list, and why it's there.
class DiscoverItem {
  const DiscoverItem({required this.card, this.reason, this.distanceKm, this.neighbourhood});

  final ExperienceCardVm card;
  final String? reason;
  final double? distanceKm;
  final String? neighbourhood;
}

/// A paid placement: always shown with its [label].
class SponsoredItem {
  const SponsoredItem({required this.placementId, required this.label, required this.item});

  final String placementId;
  final String label;
  final DiscoverItem item;
}

class DiscoverPage {
  const DiscoverPage({required this.items, this.nextCursor, this.sponsored});

  final List<DiscoverItem> items;

  /// Pass it back for the next page. Null on the last page.
  final String? nextCursor;
  final SponsoredItem? sponsored;
}

/// The month in numbers, from trips the user went on.
class WrappedVm {
  const WrappedVm({required this.month, required this.trips, required this.neighbourhoods, required this.sunrises});

  /// Any moment in that month.
  final DateTime month;
  final int trips;
  final int neighbourhoods;
  final int sunrises;
}

/// Who is booked on one session.
class GoingVm {
  const GoingVm({this.friends = const <String>[], this.total = 0, this.solo = 0});

  /// Full names of friends who let friends see their trips.
  final List<String> friends;
  final int total;

  /// People who booked just for themselves.
  final int solo;
}

/// One card in "Swipe your weekend".
class WeekendCardVm {
  const WeekendCardVm({required this.card, required this.going});

  final ExperienceCardVm card;
  final GoingVm going;
}

/// Home screen sections in one call.
class HomeFeed {
  const HomeFeed({
    required this.city,
    required this.weekend,
    required this.picked,
    required this.personalised,
    this.bestDealPercent,
    this.areaNudge,
    this.mystery,
    this.wrapped,
  });

  final City city;

  /// Everything open this weekend, best first. Home filters it by mood.
  final List<WeekendCardVm> weekend;

  /// The biggest last-minute discount in the next 72 hours, if there is one.
  final int? bestDealPercent;

  /// "Picked for you", or what's popular when [personalised] is false.
  final List<DiscoverItem> picked;
  final bool personalised;

  /// The Passport area to carry on with.
  final AreaNudgeVm? areaNudge;

  /// This city's mystery experience, if it has one.
  final MysteryVm? mystery;

  /// Only around the end of a month with trips in it.
  final WrappedVm? wrapped;
}

/// A Passport area close to its next stamp, for Home.
class AreaNudgeVm {
  const AreaNudgeVm({
    required this.slug,
    required this.name,
    required this.done,
    required this.goldAt,
    required this.toNext,
    required this.next,
    required this.listings,
  });

  final String slug;
  final String name;
  final int done;
  final int goldAt;

  /// Quests left to the [next] stamp ("Silver").
  final int toNext;
  final String next;

  /// Listings that still count toward it.
  final int listings;
}

/// Mystery experience view.
class MysteryVm {
  const MysteryVm({required this.card, required this.clues, required this.revealAt, required this.revealed, this.bookingCode});

  final ExperienceCardVm card;
  final List<String> clues;
  final DateTime revealAt;
  final bool revealed;
  final String? bookingCode;
}

enum PlanWho { solo, couple, friends, family }

enum PlanWhen { tonight, tomorrow, thisWeekend, nextWeekend }

enum PlanVibe { chill, adventurous, foodie, culture, outdoors }

/// Plan my weekend input.
class PlanRequest {
  const PlanRequest({
    required this.cityId,
    this.who = PlanWho.friends,
    this.when = PlanWhen.thisWeekend,
    this.budgetPaise = 300000,
    this.vibe = PlanVibe.adventurous,
    this.freeText = '',
  });

  final String cityId;
  final PlanWho who;
  final PlanWhen when;

  /// Per person.
  final int budgetPaise;
  final PlanVibe vibe;
  final String freeText;
}

class PlanItem {
  const PlanItem({required this.card, required this.slot, required this.reason});

  final ExperienceCardVm card;
  final SlotVm slot;
  final String reason;
}

class WeekendPlan {
  const WeekendPlan({required this.title, required this.summary, required this.items});

  final String title;
  final String summary;
  final List<PlanItem> items;

  int get totalPerPersonPaise => items.fold(0, (a, i) => a + (i.slot.deal?.dealPricePaise ?? i.card.experience.pricePaise));
}

abstract interface class ExperienceRepository {
  /// Mock AI planner: 3 plans built only from real open slots.
  Future<AppResult<List<WeekendPlan>>> planWeekend(PlanRequest request);

  Future<AppResult<List<ExperienceCategory>>> categories();
  Future<AppResult<HomeFeed>> homeFeed(String cityId);

  /// `discover()`: one ranked page of 20. Pass [DiscoverPage.nextCursor] back
  /// as [cursor] for the next.
  Future<AppResult<DiscoverPage>> discover(DiscoverRequest request, {String? cursor});

  /// Cards for the swipe view, best first, without the mystery. Skipped ones
  /// are included: the view hides them, and can bring them back.
  Future<AppResult<List<WeekendCardVm>>> swipeCards(DiscoverRequest request);

  /// Listings skipped in the last two weeks (`skipLasts`).
  Future<AppResult<Set<String>>> skips();
  Future<AppResult<void>> setSkipped(Set<String> experienceIds, {required bool skipped});
  Future<AppResult<List<ExperienceCardVm>>> search(ExperienceQuery query);
  Future<AppResult<List<ExperienceCardVm>>> deals(String cityId, DealWindow window);

  /// By id or slug.
  Future<AppResult<ExperienceDetailVm>> detail(String idOrSlug);
  Stream<ExperienceDetailVm?> watchDetail(String idOrSlug);
  Future<AppResult<List<ExperienceCardVm>>> cardsByIds(List<String> ids);
  Future<AppResult<MysteryVm>> mystery(String cityId);

  /// Search suggestions for the empty search state.
  Future<AppResult<List<String>>> popularSearches(String cityId);
}
