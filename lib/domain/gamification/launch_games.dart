/// Extras around the Passport, each behind a feature flag. Area quests are
/// always on. Squads are on; the rest wait until people book regularly.
enum LaterGame {
  xpLevels('xp_levels', 'XP and levels', 'Points for trips and reviews, levels with perks'),
  streaks('month_streaks', 'Monthly streaks', 'Months in a row with a trip. Still counted while off'),
  trivia('trip_trivia', 'Trip trivia', 'Three questions after a trip'),
  squads('squads_leaderboards', 'Squads and leaderboards', 'A shared goal with friends, and a board while XP is on'),
  wrapped('monthly_wrapped', 'Monthly Wrapped', 'A month of trips on Home');

  const LaterGame(this.key, this.title, this.description);

  final String key;
  final String title;
  final String description;

  /// Off at launch, apart from squads.
  bool get onAtLaunch => this == squads;

  static bool on(Map<String, bool> flags, LaterGame g) => flags[g.key] ?? false;
}
