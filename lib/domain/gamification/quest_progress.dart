import '../../data/enums/enums.dart';

class QuestProgressResult {
  const QuestProgressResult({required this.completedIds, required this.justCompleted, required this.advanced});

  final List<String> completedIds;

  /// The quest became complete with this check-in.
  final bool justCompleted;

  /// This check-in counted toward the quest.
  final bool advanced;
}

/// Quest progress updates only on check-in.
abstract final class QuestProgress {
  static bool isComplete({required QuestRule rule, required int requiredCount, required int itemCount, required int doneCount}) {
    switch (rule) {
      case QuestRule.all:
        return doneCount >= itemCount;
      case QuestRule.anyN:
        return doneCount >= requiredCount;
    }
  }

  static int target({required QuestRule rule, required int requiredCount, required int itemCount}) =>
      rule == QuestRule.all ? itemCount : requiredCount;

  static QuestProgressResult onCheckIn({
    required String experienceId,
    required List<String> questExperienceIds,
    required List<String> completedIds,
    required QuestRule rule,
    required int requiredCount,
    required bool alreadyCompleted,
  }) {
    if (!questExperienceIds.contains(experienceId) || completedIds.contains(experienceId)) {
      return QuestProgressResult(completedIds: completedIds, justCompleted: false, advanced: false);
    }
    final next = <String>[...completedIds, experienceId];
    final complete = isComplete(rule: rule, requiredCount: requiredCount, itemCount: questExperienceIds.length, doneCount: next.length);
    return QuestProgressResult(completedIds: next, justCompleted: complete && !alreadyCompleted, advanced: true);
  }
}
