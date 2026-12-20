import '../../data/enums/enums.dart';

/// XP only from verified actions (BUILD_PROMPT §10 "Gamification").
abstract final class XpRules {
  static const int checkIn = 100;
  static const int review = 30;
  static const int triviaCorrect = 10;
  static const int triviaDailyCap = 30;
  static const int referralCompleted = 100;
  static const int greatGuest = 50;
  static const int areaGold = 200;

  /// Trivia XP for one answer, respecting the daily cap.
  static int trivia({required bool correct, required int earnedTodayFromTrivia}) {
    if (!correct) return 0;
    final left = triviaDailyCap - earnedTodayFromTrivia;
    if (left <= 0) return 0;
    return left < triviaCorrect ? left : triviaCorrect;
  }

  /// Review XP is once per booking.
  static int reviewXp({required bool alreadyAwardedForBooking}) => alreadyAwardedForBooking ? 0 : review;

  static int fixedFor(XpSource source) => switch (source) {
    XpSource.checkIn => checkIn,
    XpSource.review => review,
    XpSource.trivia => triviaCorrect,
    XpSource.referral => referralCompleted,
    XpSource.greatGuest => greatGuest,
    // An old game; people keep the XP they won.
    XpSource.guessPlace => 50,
    XpSource.quest => areaGold,
    XpSource.streak => 0,
  };
}
