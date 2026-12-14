import '../../core/result.dart';
import '../../domain/gamification/level_rules.dart';
import '../models/models.dart';
import 'experience_repository.dart';

class BadgeVm {
  const BadgeVm({required this.badge, this.earnedAt, this.progress = 0, this.cityName, this.seenCelebration = true});

  final AppBadge badge;
  final DateTime? earnedAt;
  final double progress;
  final String? cityName;
  final bool seenCelebration;

  bool get earned => earnedAt != null;
}

class PassportVm {
  const PassportVm({
    required this.profile,
    required this.level,
    required this.quests,
    required this.badges,
    required this.streakMonths,
    required this.referralCode,
    required this.referralRewardPaise,
    required this.neighbourhoodsExplored,
    required this.neighbourhoodsTotal,
  });

  final Profile profile;
  final LevelProgress level;
  final List<QuestProgressVm> quests;
  final List<BadgeVm> badges;
  final int streakMonths;
  final String referralCode;
  final int referralRewardPaise;
  final int neighbourhoodsExplored;
  final int neighbourhoodsTotal;
}

class LevelsVm {
  const LevelsVm({
    required this.progress,
    required this.levels,
    required this.perks,
    required this.streak,
    required this.recentXp,
    required this.displayStreak,
  });

  final LevelProgress progress;
  final List<Level> levels;
  final Map<int, List<LevelPerk>> perks;
  final Streak? streak;
  final int displayStreak;
  final List<XpEvent> recentXp;
}

class NeighbourhoodMapVm {
  const NeighbourhoodMapVm({required this.city, required this.neighbourhoods, required this.explored, this.suggestedId, this.suggestion});

  final City city;
  final List<Neighbourhood> neighbourhoods;
  final Map<String, DateTime> explored;
  final String? suggestedId;
  final ExperienceCardVm? suggestion;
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

class GuessVm {
  const GuessVm({required this.game, required this.cityName, required this.attempts, required this.solved, required this.cluesRevealed});

  final GuessGame game;
  final String cityName;
  final List<GuessAttempt> attempts;
  final bool solved;
  final int cluesRevealed;
}

class GuessResult {
  const GuessResult({required this.correct, required this.xp, required this.creditPaise, required this.answer});

  final bool correct;
  final int xp;
  final int creditPaise;
  final String answer;
}

class StoryCardVm {
  const StoryCardVm({required this.card, required this.experienceTitle, this.unlockedAt, this.phrase});

  final StoryCard card;
  final String experienceTitle;
  final DateTime? unlockedAt;
  final Phrase? phrase;

  bool get unlocked => unlockedAt != null;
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
    required this.squad,
    required this.members,
    required this.questDone,
    required this.questTarget,
    required this.friendsBoard,
    required this.neighbourhoodBoard,
  });

  final Squad squad;
  final List<Profile> members;

  /// Squad quest: experiences done together this season.
  final int questDone;
  final int questTarget;
  final List<LeaderboardEntry> friendsBoard;
  final List<LeaderboardEntry> neighbourhoodBoard;
}

/// A badge waiting for its full-screen celebration.
class CelebrationVm {
  const CelebrationVm({required this.badge, required this.xpGained, required this.totalXp, this.questName, this.cityName});

  final AppBadge badge;
  final int xpGained;
  final int totalXp;
  final String? questName;
  final String? cityName;
}

abstract interface class GamificationRepository {
  Stream<PassportVm?> watchPassport();
  Future<AppResult<QuestProgressVm>> quest(String questId);
  Stream<LevelsVm?> watchLevels();
  Future<AppResult<NeighbourhoodMapVm>> neighbourhoodMap(String cityId);
  Future<AppResult<TriviaVm>> trivia(String bookingCode);
  Future<AppResult<TriviaAnswer>> answerTrivia(String questionId, int chosenIndex);
  Future<AppResult<GuessVm>> guessGame();
  Future<AppResult<GuessResult>> submitGuess(String gameId, String guess, int cluesUsed);
  Stream<List<StoryCardVm>> watchStoryCards();
  Future<AppResult<SquadVm>> squad();

  /// Badges earned but not yet celebrated.
  Stream<List<CelebrationVm>> watchPendingCelebrations();
  Future<void> markCelebrated(String badgeId);
}
