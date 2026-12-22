/// Languages the app can be used in from start to finish.
abstract final class AppLanguages {
  /// Code, own name, English name.
  ///
  /// Hindi has a first set of strings (`app_hi.arb`), but SOS, tickets,
  /// payment, cancellation and the host screens are still in English. Add
  /// `('hi', 'हिन्दी', 'Hindi')` here once they're translated and checked.
  static const List<(String, String, String)> ready = <(String, String, String)>[('en', 'English', 'English')];

  static const List<(String, String)> soon = <(String, String)>[
    ('हिन्दी', 'Hindi'),
    ('मराठी', 'Marathi'),
    ('தமிழ்', 'Tamil'),
    ('తెలుగు', 'Telugu'),
    ('ಕನ್ನಡ', 'Kannada'),
    ('বাংলা', 'Bengali'),
  ];

  /// The language to show for a saved [code]: English until it's ready. The
  /// saved choice is kept.
  static String shown(String? code) => ready.any((l) => l.$1 == code) ? code! : 'en';

  static String nameOf(String? code) => ready.firstWhere((l) => l.$1 == shown(code)).$2;
}
