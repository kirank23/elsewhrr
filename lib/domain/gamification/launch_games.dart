/// Games that wait until people book regularly. Quests and monthly streaks
/// are always on; each of these is a feature flag, off at launch.
enum LaterGame {
  xpLevels('xp_levels', 'XP and levels', 'Points for trips and reviews, levels with perks'),
  badges('badge_collection', 'Badge collection', 'Badges for activity, beyond the ones quests give'),
  trivia('trip_trivia', 'Trip trivia', 'Three questions after a trip'),
  guessThePlace('guess_the_place', 'Guess the place', 'Weekly photo puzzle'),
  neighbourhoodMap('neighbourhood_map', 'Neighbourhood map', 'Fill in the city as you go'),
  storyCards('story_cards', 'Story cards', 'Cards unlocked on trips'),
  squads('squads_leaderboards', 'Squads and leaderboards', 'Friends compete on XP'),
  wrapped('monthly_wrapped', 'Monthly Wrapped', 'A month of trips on Home');

  const LaterGame(this.key, this.title, this.description);

  final String key;
  final String title;
  final String description;

  static bool on(Map<String, bool> flags, LaterGame g) => flags[g.key] ?? false;
}
