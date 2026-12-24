/// What happens to an outdoor listing when it rains.
abstract final class RainPlan {
  static const String goAhead = 'We go ahead with a rain plan';
  static const String moveDate = 'We move the date';
  static const String refund = 'We cancel and refund';

  static const List<String> choices = <String>[goAhead, moveDate, refund];

  /// New listings in these categories must say what happens.
  static const Set<String> outdoorCategories = <String>{'walks', 'treks', 'camping', 'water'};

  static bool isMissing(String categoryId, String? plan) => outdoorCategories.contains(categoryId) && (plan ?? '').trim().isEmpty;

  /// For the Experience screen: the plan, and what it means for a guest.
  static (String plan, String? meaning) explain(String plan) => switch (plan) {
    goAhead => ('It goes ahead', 'Bring rain gear. Your host changes the route or finds cover if needed.'),
    moveDate => ('Your host moves the date', 'You pick the new date, or take a full refund.'),
    refund => ('It’s cancelled', 'You get a full refund.'),
    _ => (plan, null),
  };

  /// For cards.
  static String short(String plan) => switch (plan) {
    goAhead => 'Goes ahead in the rain',
    moveDate => 'If it rains, the date moves',
    refund => 'If it rains, full refund',
    _ => 'Has a rain plan',
  };

  /// Cards only mention rain from June to September.
  static bool isSeason(DateTime ist) => ist.month >= DateTime.june && ist.month <= DateTime.september;
}
