/// What Home says today: "Thursday? Sorted." and the line under it.
///
/// Each weekday has its own words, so two days in a row never match. People
/// get different ones on the same day, and their own change every week.
abstract final class DayPhrases {
  /// [seed] is the person, or anything random for a visitor.
  static ({String answer, String line}) of(DateTime day, String seed) {
    final week = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2024)).inDays ~/ 7;
    final answers = _answers[day.weekday - 1];
    final lines = _lines[day.weekday - 1];
    return (answer: answers[(_hash('a$seed') + week) % answers.length], line: lines[(_hash('l$seed') + week) % lines.length]);
  }

  /// The same on every device, unlike [String.hashCode].
  static int _hash(String s) => s.codeUnits.fold(7, (h, c) => (h * 31 + c) % 1000003);

  static const List<List<String>> _answers = <List<String>>[
    <String>['Handled.', 'Survived.', 'Rescued.', 'Outsmarted.', 'Softened.'],
    <String>['Upgraded.', 'Un-bored.', 'Spiced up.', 'Rebooted.', 'Saved.'],
    <String>['Halfway.', 'Conquered.', 'Unlocked.', 'Cracked.', 'Lightened.'],
    <String>['Sorted.', 'So close.', 'Covered.', 'Nailed.', 'Warmed up.'],
    <String>['Finally.', 'Freed.', 'Let’s go.', 'Unleashed.', 'Earned.'],
    <String>['All yours.', 'Go time.', 'Wide open.', 'Claimed.', 'Maxed out.'],
    <String>['Unhurried.', 'Savoured.', 'Well spent.', 'Not over.', 'Stretched.'],
  ];

  static const List<List<String>> _lines = <List<String>>[
    <String>[
      'Your inbox can wait.',
      'Give the week something to look forward to.',
      'Chai first. Then a plan.',
      'Five days to go. Book the sixth.',
      'Be the one with weekend plans already.',
    ],
    <String>[
      'Your sofa can wait.',
      'Nothing happens on a Tuesday. Prove it wrong.',
      'Your screen time could use a day off.',
      'Too early for weekend plans? Never.',
      'That group chat needs a hero.',
    ],
    <String>[
      'Downhill from here. Pick where it ends.',
      'Your calendar looks a bit serious.',
      'Midweek blues, meet Mumbai.',
      'Someone in your group has to plan it.',
      'The weekend is closer than your deadline.',
    ],
    <String>[
      'Basically Friday. Plan like it.',
      'Good spots go fast. So do good friends.',
      'Leave the sofa a goodbye note.',
      '“Let’s do something” starts here.',
      'One more sleep, then it counts.',
    ],
    <String>[
      'Log off. Head out.',
      'Out of office, into something good.',
      'Your laptop has had enough of you too.',
      'Make Monday-you jealous.',
      'The plan is: have a plan.',
    ],
    <String>[
      'The remote will survive without you.',
      'Sleep in, then step out.',
      'Laundry isn’t a personality.',
      'Today’s a good day for a good story.',
      'Your sofa has other plans today.',
    ],
    <String>[
      'Plenty of Sunday left.',
      'Beat the Sunday scaries to it.',
      'One last good thing before Monday.',
      'Your weekend isn’t done with you yet.',
      'Slow day, good company.',
    ],
  ];
}
