/// How long a card skipped in the swipe view stays away.
const Duration skipLasts = Duration(days: 14);

/// The moods on Home. Each is a simple rule, so new listings join by themselves.
enum Mood {
  touchGrass('Touch grass'),
  mainCharacter('Main character'),
  lowKey('Low-key'),
  meetPeople('Meet people'),
  brokeButBored('Broke but bored');

  const Mood(this.label);

  final String label;

  /// Anything cheaper than this is "under ₹500".
  static const int budgetPaise = 50000;

  bool matches({required String categoryId, required List<String> tags, required bool goodForSolo, required int pricePaise}) {
    bool tagged(Set<String> any) => tags.any(any.contains);
    return switch (this) {
      touchGrass => const <String>{'treks', 'camping', 'water'}.contains(categoryId) || tagged(const <String>{'nature', 'beach', 'waterfall', 'sunrise'}),
      mainCharacter => tagged(const <String>{'photography', 'sunrise', 'sunset', 'stars', 'architecture', 'art'}),
      lowKey => const <String>{'wellness', 'workshops'}.contains(categoryId) || tagged(const <String>{'low-key'}),
      meetPeople => goodForSolo || tagged(const <String>{'group event', 'solo friendly', 'friends'}),
      brokeButBored => pricePaise < budgetPaise,
    };
  }
}
