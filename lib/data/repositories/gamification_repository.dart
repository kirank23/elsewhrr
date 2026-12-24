import '../../domain/gamification/streak_rules.dart';
import '../../core/result.dart';
import '../../domain/gamification/level_rules.dart';
import '../models/models.dart';

/// Level, streak and invite code, shown under the map. The map itself comes
/// from `PassportRepository`.
class PassportVm {
  const PassportVm({required this.profile, required this.level, required this.streakMonths, required this.referralCode, required this.referralRewardPaise});

  final Profile profile;
  final LevelProgress level;
  final int streakMonths;
  final String referralCode;
  final int referralRewardPaise;
}

class LevelsVm {
  const LevelsVm({
    required this.progress,
    required this.levels,
    required this.perks,
    required this.streak,
    required this.recentXp,
    required this.displayStreak,
    this.freezesLeft = 0,
    this.months = const <(DateTime, StreakMonth)>[],
  });

  final LevelProgress progress;
  final List<Level> levels;
  final Map<int, List<LevelPerk>> perks;
  final Streak? streak;
  final int displayStreak;
  final int freezesLeft;

  /// Around this month, for the streak's timeline.
  final List<(DateTime, StreakMonth)> months;
  final List<XpEvent> recentXp;
}

class TriviaVm {
  const TriviaVm({required this.experience, required this.questions, required this.attempts, required this.xpLeftToday});

  final Experience experience;
  final List<TriviaQuestion> questions;
  final Map<String, TriviaAttempt> attempts;
  final int xpLeftToday;
}

class TriviaAnswer {
  const TriviaAnswer({required this.correct, required this.correctIndex, required this.explanation, required this.xp});

  final bool correct;
  final int correctIndex;
  final String explanation;
  final int xp;
}

class LeaderboardEntry {
  const LeaderboardEntry({required this.profile, required this.xp, required this.rank, this.isMe = false});

  final Profile profile;
  final int xp;
  final int rank;
  final bool isMe;
}

class SquadVm {
  const SquadVm({
    required this.meId,
    required this.squad,
    required this.members,
    required this.tripsDone,
    required this.tripsTarget,
    required this.friendsBoard,
    required this.neighbourhoodBoard,
  });

  final String meId;
  final Squad squad;
  final List<Profile> members;

  /// The shared goal: experiences done together.
  final int tripsDone;
  final int tripsTarget;
  final List<LeaderboardEntry> friendsBoard;
  final List<LeaderboardEntry> neighbourhoodBoard;

  bool get isOwner => squad.ownerId == meId;
  String get ownerName => members.where((m) => m.id == squad.ownerId).firstOrNull?.fullName.split(' ').first ?? 'the owner';
}

abstract interface class GamificationRepository {
  Stream<PassportVm?> watchPassport();
  Stream<LevelsVm?> watchLevels();
  Future<AppResult<TriviaVm>> trivia(String bookingCode);
  Future<AppResult<TriviaAnswer>> answerTrivia(String questionId, int chosenIndex);
  Future<AppResult<SquadVm>> squad();

  /// A person is in one squad at a time. Only friends can be added; they are
  /// told, and can leave whenever they like.
  Future<AppResult<void>> createSquad({required String name, required String emoji, required Set<String> friendIds});

  /// These three are for the person who started the squad.
  Future<AppResult<void>> editSquad({required String name, required String emoji});
  Future<AppResult<void>> addToSquad(Set<String> friendIds);
  Future<AppResult<void>> removeFromSquad(String userId);

  /// Deletes the squad when you started it.
  Future<AppResult<void>> leaveSquad();
}
