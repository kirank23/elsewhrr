/// One completed experience, as badge rules see it.
class BadgeFact {
  const BadgeFact({
    required this.categoryId,
    required this.cityId,
    required this.tags,
    required this.startsAtIst,
    required this.wasSplit,
    required this.squadMembersOnBooking,
  });

  final String categoryId;
  final String cityId;
  final List<String> tags;

  /// Wall-clock start in IST (fields read as IST).
  final DateTime startsAtIst;
  final bool wasSplit;

  /// Squad members (including the user) on the same booking.
  final int squadMembersOnBooking;
}

/// Activity badges (quest badges are awarded by quests). Returns the slugs
/// the user qualifies for given their checked-in experiences.
abstract final class BadgeRules {
  static const int squadQuestTarget = 3;

  static Set<String> qualifies(List<BadgeFact> facts, {DateTime? seasonalFrom, DateTime? seasonalTo}) {
    int count(bool Function(BadgeFact f) t) => facts.where(t).length;
    final out = <String>{};
    if (count((f) => f.categoryId == 'walks') >= 1) out.add('story-seeker');
    if (count((f) => f.categoryId == 'food') >= 1) out.add('first-bite');
    if (count((f) => f.categoryId == 'food') >= 3) out.add('street-food-scholar');
    if (facts.where((f) => f.categoryId == 'food').map((f) => f.cityId).toSet().length >= 3) out.add('spice-route');
    if (count((f) => f.categoryId == 'treks') >= 1) out.add('first-summit');
    if (count((f) => f.categoryId == 'treks') >= 5) out.add('peak-bagger');
    if (count((f) => f.tags.contains('monsoon')) >= 3) out.add('rain-chaser');
    if (count((f) => f.wasSplit) >= 1) out.add('plus-one');
    if (squadProgress(facts) >= squadQuestTarget) out.add('squad-goals');
    if (count((f) => f.startsAtIst.hour >= 19 || f.categoryId == 'nightlife') >= 3) out.add('night-owl');
    if (seasonalFrom != null && seasonalTo != null) {
      // Seasonal window compared on IST wall-clock month/day.
      final inSeason = facts.any((f) => f.startsAtIst.month >= 6 && f.startsAtIst.month <= 9);
      if (inSeason) out.add('monsoon-starter');
    }
    return out;
  }

  /// Experiences done with at least 3 squad members on the booking.
  static int squadProgress(List<BadgeFact> facts) => facts.where((f) => f.squadMembersOnBooking >= 3).length;

  /// Progress toward a not-yet-earned activity badge (0..1), for the
  /// water-fill state.
  static double progress(String slug, List<BadgeFact> facts) {
    double frac(int have, int need) => (have / need).clamp(0, 1).toDouble();
    int count(bool Function(BadgeFact f) t) => facts.where(t).length;
    return switch (slug) {
      'street-food-scholar' => frac(count((f) => f.categoryId == 'food'), 3),
      'spice-route' => frac(facts.where((f) => f.categoryId == 'food').map((f) => f.cityId).toSet().length, 3),
      'peak-bagger' => frac(count((f) => f.categoryId == 'treks'), 5),
      'rain-chaser' => frac(count((f) => f.tags.contains('monsoon')), 3),
      'squad-goals' => frac(squadProgress(facts), squadQuestTarget),
      'night-owl' => frac(count((f) => f.startsAtIst.hour >= 19 || f.categoryId == 'nightlife'), 3),
      _ => 0,
    };
  }
}
