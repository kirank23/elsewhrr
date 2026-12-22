import 'package:flutter/foundation.dart' show setEquals;

import '../../core/result.dart';
import '../../domain/discovery/quick_filter.dart';
import '../../domain/discovery/ranking.dart';
import '../enums/enums.dart';
import '../models/models.dart';

enum ExperienceSort { recommended, soonest, priceLow, priceHigh, rating }

enum ExperienceTimeOfDay { morning, afternoon, evening, night }

enum DealWindow { tonight, tomorrow, weekend }

/// Search and filter options.
class ExperienceQuery {
  const ExperienceQuery({
    this.cityId,
    this.text = '',
    this.categoryIds = const <String>{},
    this.types = const <String>{},
    this.minPricePaise,
    this.maxPricePaise,
    this.minDurationMinutes,
    this.maxDurationMinutes,
    this.timeOfDay = const <ExperienceTimeOfDay>{},
    this.quick = const <QuickFilter>{},
    this.difficulties = const <DifficultyLevel>{},
    this.from,
    this.to,
    this.beginnerOnly = false,
    this.soloOnly = false,
    this.dealsOnly = false,
    this.tags = const <String>{},
    this.goodFor = const <String>{},
    this.accessibility = const <String>{},
    this.neighbourhoodIds = const <String>{},
    this.nearStation = false,
    this.guests = 1,
    this.languages = const <String>{},
    this.originalsOnly = false,
    this.sort = ExperienceSort.recommended,
  });

  final String? cityId;
  final String text;
  final Set<String> categoryIds;
  final Set<String> types;
  final int? minPricePaise;
  final int? maxPricePaise;
  final int? minDurationMinutes;
  final int? maxDurationMinutes;
  final Set<ExperienceTimeOfDay> timeOfDay;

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
  final Set<String> goodFor;
  final Set<String> accessibility;
  final Set<String> neighbourhoodIds;

  /// The meeting point is a short walk from a railway station.
  final bool nearStation;

  /// "Who" in search: listings that take this many, on a session with room.
  final int guests;

  /// Languages the host offers, lower case ("english"). Any one fits.
  final Set<String> languages;

  /// Elsewhrr Originals: hosted by a Star Host.
  final bool originalsOnly;
  final ExperienceSort sort;

  /// Filters from the Filters sheet, leaving out where, when and who.
  int get refineCount =>
      (types.isNotEmpty ? 1 : 0) +
      (minPricePaise != null || maxPricePaise != null ? 1 : 0) +
      (minDurationMinutes != null || maxDurationMinutes != null ? 1 : 0) +
      (timeOfDay.isNotEmpty ? 1 : 0) +
      (goodFor.isNotEmpty ? 1 : 0) +
      (languages.isNotEmpty ? 1 : 0) +
      (accessibility.isNotEmpty ? 1 : 0) +
      (originalsOnly ? 1 : 0) +
      (dealsOnly ? 1 : 0);

  int get activeFilterCount =>
      (categoryIds.isNotEmpty ? 1 : 0) +
      (types.isNotEmpty ? 1 : 0) +
      (minPricePaise != null || maxPricePaise != null ? 1 : 0) +
      (minDurationMinutes != null || maxDurationMinutes != null ? 1 : 0) +
      (timeOfDay.isNotEmpty ? 1 : 0) +
      quick.length +
      (difficulties.isNotEmpty ? 1 : 0) +
      (from != null || to != null ? 1 : 0) +
      (beginnerOnly ? 1 : 0) +
      (soloOnly ? 1 : 0) +
      (dealsOnly ? 1 : 0) +
      tags.length +
      goodFor.length +
      accessibility.length +
      (neighbourhoodIds.isNotEmpty ? 1 : 0) +
      (nearStation ? 1 : 0) +
      (languages.isNotEmpty ? 1 : 0) +
      (originalsOnly ? 1 : 0);

  ExperienceQuery copyWith({
    String? cityId,
    String? text,
    Set<String>? categoryIds,
    Set<String>? types,
    int? Function()? minPricePaise,
    int? Function()? maxPricePaise,
    int? Function()? minDurationMinutes,
    int? Function()? maxDurationMinutes,
    Set<ExperienceTimeOfDay>? timeOfDay,
    Set<QuickFilter>? quick,
    Set<DifficultyLevel>? difficulties,
    DateTime? Function()? from,
    DateTime? Function()? to,
    bool? beginnerOnly,
    bool? soloOnly,
    bool? dealsOnly,
    Set<String>? tags,
    Set<String>? goodFor,
    Set<String>? accessibility,
    Set<String>? neighbourhoodIds,
    bool? nearStation,
    int? guests,
    Set<String>? languages,
    bool? originalsOnly,
    ExperienceSort? sort,
  }) => ExperienceQuery(
    cityId: cityId ?? this.cityId,
    text: text ?? this.text,
    categoryIds: categoryIds ?? this.categoryIds,
    types: types ?? this.types,
    minPricePaise: minPricePaise != null ? minPricePaise() : this.minPricePaise,
    quick: quick ?? this.quick,
    maxPricePaise: maxPricePaise != null ? maxPricePaise() : this.maxPricePaise,
    minDurationMinutes: minDurationMinutes != null ? minDurationMinutes() : this.minDurationMinutes,
    maxDurationMinutes: maxDurationMinutes != null ? maxDurationMinutes() : this.maxDurationMinutes,
    timeOfDay: timeOfDay ?? this.timeOfDay,
    difficulties: difficulties ?? this.difficulties,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    beginnerOnly: beginnerOnly ?? this.beginnerOnly,
    soloOnly: soloOnly ?? this.soloOnly,
    dealsOnly: dealsOnly ?? this.dealsOnly,
    tags: tags ?? this.tags,
    goodFor: goodFor ?? this.goodFor,
    accessibility: accessibility ?? this.accessibility,
    neighbourhoodIds: neighbourhoodIds ?? this.neighbourhoodIds,
    nearStation: nearStation ?? this.nearStation,
    guests: guests ?? this.guests,
    languages: languages ?? this.languages,
    originalsOnly: originalsOnly ?? this.originalsOnly,
    sort: sort ?? this.sort,
  );

  /// Clears the filters, keeping where, when and who.
  ExperienceQuery cleared() => ExperienceQuery(
    cityId: cityId,
    text: text,
    neighbourhoodIds: neighbourhoodIds,
    from: from,
    to: to,
    guests: guests,
    sort: sort,
  );

  @override
  bool operator ==(Object other) =>
      other is ExperienceQuery &&
      other.cityId == cityId &&
      other.text == text &&
      setEquals(other.categoryIds, categoryIds) &&
      setEquals(other.types, types) &&
      other.minPricePaise == minPricePaise &&
      other.maxPricePaise == maxPricePaise &&
      other.minDurationMinutes == minDurationMinutes &&
      other.maxDurationMinutes == maxDurationMinutes &&
      setEquals(other.timeOfDay, timeOfDay) &&
      setEquals(other.quick, quick) &&
      setEquals(other.difficulties, difficulties) &&
      other.from == from &&
      other.to == to &&
      other.beginnerOnly == beginnerOnly &&
      other.soloOnly == soloOnly &&
      other.dealsOnly == dealsOnly &&
      setEquals(other.tags, tags) &&
      setEquals(other.goodFor, goodFor) &&
      setEquals(other.accessibility, accessibility) &&
      setEquals(other.neighbourhoodIds, neighbourhoodIds) &&
      other.nearStation == nearStation &&
      other.guests == guests &&
      setEquals(other.languages, languages) &&
      other.originalsOnly == originalsOnly &&
      other.sort == sort;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    cityId,
    text,
    Object.hashAllUnordered(categoryIds),
    Object.hashAllUnordered(types),
    minPricePaise,
    maxPricePaise,
    minDurationMinutes,
    maxDurationMinutes,
    Object.hashAllUnordered(timeOfDay),
    Object.hashAllUnordered(quick),
    Object.hashAllUnordered(difficulties),
    from,
    to,
    beginnerOnly,
    soloOnly,
    dealsOnly,
    Object.hashAllUnordered(tags),
    Object.hashAllUnordered(goodFor),
    Object.hashAllUnordered(accessibility),
    Object.hashAllUnordered(neighbourhoodIds),
    nearStation,
    guests,
    Object.hashAllUnordered(languages),
    originalsOnly,
    sort,
  ]);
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
  int get hashCode =>
      Object.hash(rail, cityId, areaSlug, filters, sort, position);
}

/// A listing in a ranked list, and why it's there.
class DiscoverItem {
  const DiscoverItem({
    required this.card,
    this.reason,
    this.distanceKm,
    this.neighbourhood,
    this.dateSelected = false,
    this.contextTag,
  });

  final ExperienceCardVm card;
  final String? reason;
  final double? distanceKm;
  final String? neighbourhood;
  final bool dateSelected;
  final String? contextTag;
}

class DiscoverPage {
  const DiscoverPage({required this.items, this.nextCursor});

  final List<DiscoverItem> items;

  /// Pass it back for the next page. Null on the last page.
  final String? nextCursor;
}

/// The month in numbers, from trips the user went on.
class WrappedVm {
  const WrappedVm({
    required this.month,
    required this.trips,
    required this.neighbourhoods,
    required this.sunrises,
  });

  /// Any moment in that month.
  final DateTime month;
  final int trips;
  final int neighbourhoods;
  final int sunrises;
}

/// Who is booked on one session.
class GoingVm {
  const GoingVm({
    this.friends = const <String>[],
    this.total = 0,
    this.solo = 0,
  });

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
  const MysteryVm({
    required this.card,
    required this.clues,
    required this.revealAt,
    required this.revealed,
    this.bookingCode,
  });

  final ExperienceCardVm card;
  final List<String> clues;
  final DateTime revealAt;
  final bool revealed;
  final String? bookingCode;
}

enum PlanWho { solo, couple, friends, family }

enum PlanWhen { today, tonight, tomorrow, thisWeekend, nextWeekend, custom }

enum PlanVibe {
  chill,
  adventurous,
  foodie,
  culture,
  outdoors,
  nightlife,
  creative,
  wellness,
  heritage,
}

/// Plan my day input.
class PlanRequest {
  const PlanRequest({
    required this.cityId,
    this.who = PlanWho.solo,
    this.when = PlanWhen.thisWeekend,
    this.budgetPaise = 300000,
    this.minBudgetPaise = 0,
    this.vibes = const <PlanVibe>{PlanVibe.adventurous},
    this.date,
    this.freeText = '',
  });

  final String cityId;
  final PlanWho who;
  final PlanWhen when;

  /// Per person.
  final int budgetPaise;
  final int minBudgetPaise;
  final Set<PlanVibe> vibes;
  final DateTime? date;
  final String freeText;
}

class PlanItem {
  const PlanItem({
    required this.card,
    required this.slot,
    required this.reason,
  });

  final ExperienceCardVm card;
  final SlotVm slot;
  final String reason;
}

class WeekendPlan {
  const WeekendPlan({
    required this.title,
    required this.summary,
    required this.items,
  });

  final String title;
  final String summary;
  final List<PlanItem> items;

  int get totalPerPersonPaise => items.fold(
    0,
    (a, i) => a + (i.slot.deal?.dealPricePaise ?? i.card.experience.pricePaise),
  );
}

abstract interface class ExperienceRepository {
  /// Mock AI planner: 3 plans built only from real open slots.
  Future<AppResult<List<WeekendPlan>>> planWeekend(PlanRequest request);

  Future<AppResult<List<ExperienceCategory>>> categories();
  Future<AppResult<HomeFeed>> homeFeed(String cityId);

  /// `discover()`: one ranked page of 20. Pass [DiscoverPage.nextCursor] back
  /// as [cursor] for the next.
  Future<AppResult<DiscoverPage>> discover(
    DiscoverRequest request, {
    String? cursor,
  });

  /// Cards for the swipe view, best first, without the mystery. Skipped ones
  /// are included: the view hides them, and can bring them back.
  Future<AppResult<List<WeekendCardVm>>> swipeCards(DiscoverRequest request);

  /// Listings skipped in the last two weeks (`skipLasts`).
  Future<AppResult<Set<String>>> skips();
  Future<AppResult<void>> setSkipped(
    Set<String> experienceIds, {
    required bool skipped,
  });
  Future<AppResult<List<ExperienceCardVm>>> search(ExperienceQuery query);
  Future<AppResult<List<ExperienceCardVm>>> deals(
    String cityId,
    DealWindow window,
  );

  /// By id or slug.
  Future<AppResult<ExperienceDetailVm>> detail(String idOrSlug);
  Stream<ExperienceDetailVm?> watchDetail(String idOrSlug);
  Future<AppResult<List<ExperienceCardVm>>> cardsByIds(List<String> ids);
  Future<AppResult<MysteryVm>> mystery(String cityId);

  /// Search suggestions for the empty search state.
  Future<AppResult<List<String>>> popularSearches(String cityId);
}
