/// Host onboarding checklist, in order. Keys are stored in
/// `hosts.onboarding_steps` (jsonb map of key → done).
abstract final class OnboardingSteps {
  static const String account = 'account';
  static const String id = 'id';
  static const String firstListing = 'first_listing';
  static const String trialVisit = 'trial_visit';
  static const String payout = 'payout';
  static const String goLive = 'go_live';
  static const String sosHelp = 'sos_help';

  static const List<(String, String, String)> all = <(String, String, String)>[
    (account, 'Account created', 'Welcome to Elsewhrr'),
    (id, 'ID verified', 'Checked by our team'),
    (firstListing, 'Submit your listing', 'Our team reviews it in 1 to 2 days'),
    (trialVisit, 'Book your trial visit', 'Someone from our team joins one of your sessions for free. It’s how we keep every Elsewhrr experience great.'),
    (payout, 'Add payout details', 'Where we send your earnings every Friday'),
    (goLive, 'Go live', 'Show up in search, plans and quests'),
  ];

  /// The state a newly approved host starts in (the trial visit happens
  /// before approval).
  static const Map<String, bool> afterApproval = <String, bool>{account: true, id: true, trialVisit: true, firstListing: false, payout: false, goLive: false};

  static int done(Map<String, bool> steps) => all.where((s) => steps[s.$1] ?? false).length;

  /// The first step still to do, or null.
  static String? next(Map<String, bool> steps) => all.map((s) => s.$1).where((k) => !(steps[k] ?? false)).firstOrNull;
}
