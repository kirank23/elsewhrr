/// Languages a listing is hosted in. Hosts add them as tags ("hindi"); every
/// listing is hosted in English unless it says otherwise.
abstract final class ListingLanguages {
  /// In the order the Filters sheet lists them.
  static const List<String> all = <String>[
    'english',
    'hindi',
    'marathi',
    'gujarati',
    'tamil',
    'bengali',
    'french',
    'german',
    'spanish',
  ];

  static Set<String> of(Iterable<String> tags) {
    final lower = <String>{for (final t in tags) t.toLowerCase()};
    final named = <String>{for (final l in all) if (lower.contains(l)) l};
    return named.isEmpty ? const <String>{'english'} : named;
  }

  /// "English", "English and Hindi", "English, Hindi and Marathi".
  static String say(Set<String> languages) {
    final names = <String>[
      for (final l in all)
        if (languages.contains(l)) label(l),
    ];
    if (names.length <= 1) return names.firstOrNull ?? 'English';
    return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  static String label(String l) =>
      l.isEmpty ? l : l[0].toUpperCase() + l.substring(1);
}
