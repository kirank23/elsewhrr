/// Host onboarding checklist, in order. Keys are stored in
/// `hosts.onboarding_steps` (jsonb map of key → done).
abstract final class OnboardingSteps {
  static const String account = 'account';
  static const String id = 'id';
  static const String trialVisit = 'trial_visit';
  static const String payout = 'payout';
  static const String firstListing = 'first_listing';

  static const List<(String, String, String)> all = <(String, String, String)>[
    (account, 'Create your account', 'Done when you signed up.'),
    (id, 'Verify your ID', 'Aadhaar or PAN, checked by our team.'),
    (trialVisit, 'Trial visit', 'Someone from Wanderture joins one session to check safety and quality.'),
    (payout, 'Add a payout account', 'Where your earnings go, 24 hours after each session.'),
    (firstListing, 'Publish your first listing', 'Use the AI listing writer to get started fast.'),
  ];

  /// The state a newly approved host starts in (the trial visit happens
  /// before approval).
  static const Map<String, bool> afterApproval = <String, bool>{account: true, id: true, trialVisit: true, payout: false, firstListing: false};

  static int done(Map<String, bool> steps) => all.where((s) => steps[s.$1] ?? false).length;
}
