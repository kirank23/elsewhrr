/// The quick filters on Home. Each is a rule over what a listing already says,
/// so new listings join by themselves.
enum QuickFilter {
  couples('For couples'),
  groups('Group friendly'),
  indoor('Indoor'),
  outdoor('Outdoor'),
  beginner('Beginner friendly'),
  family('Family friendly'),

  /// The most booked in the last 30 days.
  trending('Trending now');

  const QuickFilter(this.label);

  final String label;

  static const int groupSize = 10;
  static const int familyAge = 10;

  /// How many listings in a city count as trending.
  static const int trendingCount = 10;

  /// Nothing is both, so picking one takes the other off.
  QuickFilter? get opposite => switch (this) {
    indoor => outdoor,
    outdoor => indoor,
    _ => null,
  };

  bool matches({
    required String categoryId,
    required List<String> tags,
    required int maxGroupSize,
    required int? minAge,
    required bool isEasy,
    required bool beginnerFriendly,
    required bool isTrending,
  }) {
    bool tagged(Set<String> any) => tags.any(any.contains);
    final inside = categoryId == 'workshops' || tagged(const <String>{'indoor', 'cooking'});
    return switch (this) {
      couples => tagged(const <String>{'date idea', 'sunset', 'stars', 'evening', 'low-key'}),
      groups => maxGroupSize >= groupSize,
      indoor => inside,
      outdoor =>
        !inside &&
            (const <String>{'walks', 'treks', 'camping', 'water'}.contains(categoryId) ||
                tagged(const <String>{'nature', 'beach', 'sunrise', 'sunset', 'cycling', 'fort', 'street food'})),
      beginner => beginnerFriendly,
      family => isEasy && (minAge ?? 0) <= familyAge && categoryId != 'nightlife' && !tagged(const <String>{'overnight', 'night', 'beer'}),
      trending => isTrending,
    };
  }
}
