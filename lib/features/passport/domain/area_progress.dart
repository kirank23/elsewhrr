import 'package:flutter/foundation.dart';

import 'area_quest.dart';

enum AreaStatus { live, comingSoon }

/// The stamp an area has earned.
enum Tier {
  none('New'),
  bronze('Bronze'),
  silver('Silver'),
  gold('Gold');

  const Tier(this.label);

  final String label;
}

/// Thresholds and the gold reward. They come from the backend, so widgets
/// never hold these numbers.
@immutable
class PassportRules {
  const PassportRules({
    required this.bronzeAt,
    required this.silverAt,
    required this.goldAt,
    required this.minNonSeasonal,
    required this.rewardPaise,
    required this.rewardDays,
  });

  factory PassportRules.fromJson(Map<String, dynamic> j) {
    final reward = j['gold_reward'] as Map<String, dynamic>;
    return PassportRules(
      bronzeAt: j['bronze_at'] as int,
      silverAt: j['silver_at'] as int,
      goldAt: j['gold_at'] as int,
      minNonSeasonal: j['min_non_seasonal_to_go_live'] as int,
      rewardPaise: reward['amount_paise'] as int,
      rewardDays: reward['valid_days'] as int,
    );
  }

  /// The progress bar has a part for each quest up to gold.
  static const int maxGold = 20;

  final int bronzeAt;
  final int silverAt;
  final int goldAt;
  final int minNonSeasonal;
  final int rewardPaise;
  final int rewardDays;

  /// New areas start at the number of available activities, then grow as
  /// hosts add more. Established areas retain the configured thresholds.
  PassportRules forQuestCount(int count) {
    if (count <= 0 || count >= goldAt) return this;
    final target = count.clamp(1, goldAt);
    final bronze = ((target + 2) ~/ 3).clamp(1, target);
    final silver = ((target * 2 + 2) ~/ 3).clamp(bronze, target);
    return PassportRules(
      bronzeAt: bronze,
      silverAt: silver,
      goldAt: target,
      minNonSeasonal: minNonSeasonal,
      rewardPaise: rewardPaise,
      rewardDays: rewardDays,
    );
  }

  /// [wasGold] keeps gold for good, even if quests are later retired.
  Tier tierFor(int completed, {bool wasGold = false}) {
    if (wasGold || completed >= goldAt) return Tier.gold;
    if (completed >= silverAt) return Tier.silver;
    if (completed >= bronzeAt) return Tier.bronze;
    return Tier.none;
  }

  int thresholdOf(Tier t) => switch (t) {
    Tier.none => 0,
    Tier.bronze => bronzeAt,
    Tier.silver => silverAt,
    Tier.gold => goldAt,
  };

  /// The next stamp to earn, null once gold.
  Tier? nextAfter(Tier t) => t == Tier.gold ? null : Tier.values[t.index + 1];

  /// An area opens by itself with enough quests that can be done all year.
  bool canGoLive(Iterable<AreaQuest> quests) =>
      quests.where((q) => q.kind != QuestKind.seasonal).length >=
      minNonSeasonal;
}

@immutable
class AreaProgress {
  const AreaProgress({
    required this.areaId,
    required this.status,
    required this.completed,
    required this.tier,
    required this.rules,
  });

  final String areaId;
  final AreaStatus status;
  final int completed;
  final Tier tier;
  final PassportRules rules;

  bool get isLive => status == AreaStatus.live;
  bool get isGold => tier == Tier.gold;
  bool get inProgress => isLive && !isGold && completed > 0;

  /// What the ten-part bar shows; more than gold still reads as full.
  int get shown => isGold ? rules.goldAt : completed.clamp(0, rules.goldAt);

  Tier? get next => rules.nextAfter(tier);
  int get toNext => next == null ? 0 : rules.thresholdOf(next!) - completed;
}

@immutable
class CityPassport {
  const CityPassport({
    required this.cityId,
    required this.areas,
    required this.recentAreaIds,
    required this.rules,
  });

  final String cityId;
  final Map<String, AreaProgress> areas;
  final List<String> recentAreaIds;
  final PassportRules rules;

  /// The quests that earn gold in this area: fewer where there are fewer.
  int goldAtFor(String areaId) => areas[areaId]?.rules.goldAt ?? rules.goldAt;

  int get goldCount => areas.values.where((a) => a.isGold).length;
  int get inProgressCount => areas.values.where((a) => a.inProgress).length;
  int get areaCount => areas.length;

  /// Completed quests divided by the live-area capacity, excluding coming-soon areas.
  int get printedPercent {
    final live = areas.values.where((a) => a.isLive).toList();
    final total = live.fold<int>(0, (sum, area) => sum + area.rules.goldAt);
    if (total == 0) return 0;
    final done = live.fold<int>(0, (sum, area) => sum + area.shown);
    return (done * 100 / total).round().clamp(0, 100);
  }
}

/// An area with its quests.
@immutable
class AreaDetail {
  const AreaDetail({
    required this.id,
    required this.name,
    required this.progress,
    required this.quests,
    this.regionLabel,
    this.description,
  });

  final String id;
  final String name;
  final String? regionLabel;
  final String? description;
  final AreaProgress progress;
  final List<AreaQuest> quests;
}

/// A gold stamp, for the profile and the celebration.
@immutable
class AreaStamp {
  const AreaStamp({
    required this.areaId,
    required this.areaName,
    required this.cityName,
    required this.goldAt,
    this.rewardCode,
    this.rewardPaise = 0,
    this.rewardEndsAt,
    this.seen = true,
  });

  final String areaId;
  final String areaName;
  final String cityName;
  final DateTime goldAt;
  final String? rewardCode;
  final int rewardPaise;
  final DateTime? rewardEndsAt;
  final bool seen;
}
