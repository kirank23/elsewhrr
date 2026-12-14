import 'package:flutter/foundation.dart' show setEquals;

import '../../core/result.dart';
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
    this.maxPricePaise,
    this.difficulties = const <DifficultyLevel>{},
    this.from,
    this.to,
    this.beginnerOnly = false,
    this.soloOnly = false,
    this.dealsOnly = false,
    this.sort = ExperienceSort.recommended,
  });

  final String? cityId;
  final String text;
  final Set<String> categoryIds;
  final int? maxPricePaise;
  final Set<DifficultyLevel> difficulties;
  final DateTime? from;
  final DateTime? to;
  final bool beginnerOnly;
  final bool soloOnly;
  final bool dealsOnly;
  final ExperienceSort sort;

  int get activeFilterCount =>
      (categoryIds.isNotEmpty ? 1 : 0) +
      (maxPricePaise != null ? 1 : 0) +
      (difficulties.isNotEmpty ? 1 : 0) +
      (from != null || to != null ? 1 : 0) +
      (beginnerOnly ? 1 : 0) +
      (soloOnly ? 1 : 0) +
      (dealsOnly ? 1 : 0);

  ExperienceQuery copyWith({
    String? cityId,
    String? text,
    Set<String>? categoryIds,
    int? Function()? maxPricePaise,
    Set<DifficultyLevel>? difficulties,
    DateTime? Function()? from,
    DateTime? Function()? to,
    bool? beginnerOnly,
    bool? soloOnly,
    bool? dealsOnly,
    ExperienceSort? sort,
  }) => ExperienceQuery(
    cityId: cityId ?? this.cityId,
    text: text ?? this.text,
    categoryIds: categoryIds ?? this.categoryIds,
    maxPricePaise: maxPricePaise != null ? maxPricePaise() : this.maxPricePaise,
    difficulties: difficulties ?? this.difficulties,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    beginnerOnly: beginnerOnly ?? this.beginnerOnly,
    soloOnly: soloOnly ?? this.soloOnly,
    dealsOnly: dealsOnly ?? this.dealsOnly,
    sort: sort ?? this.sort,
  );

  ExperienceQuery cleared() => ExperienceQuery(cityId: cityId, text: text, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is ExperienceQuery &&
      other.cityId == cityId &&
      other.text == text &&
      setEquals(other.categoryIds, categoryIds) &&
      other.maxPricePaise == maxPricePaise &&
      setEquals(other.difficulties, difficulties) &&
      other.from == from &&
      other.to == to &&
      other.beginnerOnly == beginnerOnly &&
      other.soloOnly == soloOnly &&
      other.dealsOnly == dealsOnly &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    cityId,
    text,
    Object.hashAllUnordered(categoryIds),
    maxPricePaise,
    Object.hashAllUnordered(difficulties),
    from,
    to,
    beginnerOnly,
    soloOnly,
    dealsOnly,
    sort,
  );
}

/// Home screen sections in one call.
class HomeFeed {
  const HomeFeed({
    required this.city,
    required this.categories,
    required this.thisWeekend,
    required this.deals,
    required this.groupEvents,
    required this.recommended,
    this.activeQuest,
  });

  final City city;
  final List<ExperienceCategory> categories;
  final List<ExperienceCardVm> thisWeekend;
  final List<ExperienceCardVm> deals;
  final List<ExperienceCardVm> groupEvents;
  final List<ExperienceCardVm> recommended;
  final QuestProgressVm? activeQuest;
}

/// A quest with the user's progress (shared with Passport).
class QuestProgressVm {
  const QuestProgressVm({
    required this.quest,
    required this.badge,
    required this.items,
    required this.completedIds,
    required this.target,
    this.completedAt,
    this.rewardCode,
    this.cityName,
    this.covers = const <String, String>{},
  });

  final Quest quest;
  final AppBadge badge;
  final List<Experience> items;
  final List<String> completedIds;
  final int target;
  final DateTime? completedAt;
  final String? rewardCode;
  final String? cityName;

  /// Cover image per experience id.
  final Map<String, String> covers;

  int get done => completedIds.length > target ? target : completedIds.length;
  double get fraction => target == 0 ? 0 : done / target;
  bool get isComplete => completedAt != null;

  Experience? get nextItem {
    for (final e in items) {
      if (!completedIds.contains(e.id)) return e;
    }
    return null;
  }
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
