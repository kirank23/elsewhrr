import 'package:flutter/foundation.dart';

enum QuestKind {
  booked('Book'),
  selfGuided('Self-guided'),
  seasonal('Seasonal'),
  social('With friends');

  const QuestKind(this.label);

  final String label;
}

/// The months a seasonal quest can be done in (1 = January).
@immutable
class QuestSeason {
  const QuestSeason(this.months);

  final List<int> months;

  bool includes(DateTime istDate) => months.contains(istDate.month);
}

/// Where a quest happens and how close you have to be to check in.
@immutable
class QuestPlace {
  const QuestPlace({required this.lat, required this.lng, this.radiusM = 150});

  final double lat;
  final double lng;
  final int radiusM;
}

@immutable
class AreaQuest {
  const AreaQuest({
    required this.id,
    required this.areaId,
    required this.sort,
    required this.title,
    required this.kind,
    required this.meta,
    this.experienceSlug,
    this.place,
    this.season,
    this.completedAt,
    this.photoPath,
  });

  final String id;

  /// The area's slug, as in the city map.
  final String areaId;
  final int sort;
  final String title;
  final QuestKind kind;
  final String meta;

  /// The listing to book, for quests a host runs.
  final String? experienceSlug;
  final QuestPlace? place;
  final QuestSeason? season;
  final DateTime? completedAt;
  final String? photoPath;

  bool get done => completedAt != null;

  bool inSeason(DateTime istDate) => season?.includes(istDate) ?? true;
}
