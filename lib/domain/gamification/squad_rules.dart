/// The squad's shared goal.
abstract final class SquadRules {
  /// Small enough for everyone to know each other.
  static const int maxMembers = 10;
  static const int maxName = 24;

  static const int tripsTarget = 3;

  /// Squad members, you included, who must be on the same booking.
  static const int minTogether = 3;

  /// Of your finished trips, how many counted. [togetherPerTrip] has the
  /// number of squad members on each.
  static int progress(Iterable<int> togetherPerTrip) => togetherPerTrip.where((n) => n >= minTogether).length;
}
