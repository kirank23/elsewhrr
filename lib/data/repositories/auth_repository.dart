import '../../core/result.dart';
import '../enums/enums.dart';

enum OtpChannel { whatsapp, sms }

/// Codes go by WhatsApp only for now. Turn on to offer "Send via SMS" on Login
/// and to resend codes by SMS.
const bool smsCodesEnabled = false;

enum SocialProvider { google, apple }

/// The first screen to show, as `my_session_state()` names it.
enum StartScreen {
  welcome('welcome'),
  profileSetup('profile_setup'),
  home('home');

  const StartScreen(this.dbValue);

  final String dbValue;
}

/// Result of `my_session_state()`.
class SessionState {
  const SessionState({required this.signedIn, required this.onboarded, required this.startScreen, required this.roles, this.hostId});

  final bool signedIn;
  final bool onboarded;
  final StartScreen startScreen;
  final Set<AppRole> roles;
  final String? hostId;
}

/// The signed-in user.
class AppSession {
  const AppSession({required this.userId, required this.phoneE164, required this.roles, required this.needsProfileSetup, this.hostMode = false});

  final String userId;
  final String? phoneE164;
  final Set<AppRole> roles;
  final bool needsProfileSetup;

  /// The user switched the app to host mode (Profile → Host mode).
  final bool hostMode;

  bool get isHost => roles.contains(AppRole.host);
  bool get isAdmin => roles.contains(AppRole.admin) || roles.contains(AppRole.adminFinance) || roles.contains(AppRole.support);
  bool get isFinanceAdmin => roles.contains(AppRole.adminFinance);

  AppSession copyWith({Set<AppRole>? roles, bool? needsProfileSetup, bool? hostMode}) => AppSession(
    userId: userId,
    phoneE164: phoneE164,
    roles: roles ?? this.roles,
    needsProfileSetup: needsProfileSetup ?? this.needsProfileSetup,
    hostMode: hostMode ?? this.hostMode,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'user_id': userId,
    'phone': phoneE164,
    'roles': roles.map((r) => r.dbValue).toList(),
    'needs_setup': needsProfileSetup,
    'host_mode': hostMode,
  };

  factory AppSession.fromJson(Map<String, dynamic> j) => AppSession(
    userId: j['user_id'] as String,
    phoneE164: j['phone'] as String?,
    roles: <AppRole>{for (final r in (j['roles'] as List<dynamic>? ?? const <dynamic>[])) AppRole.values.firstWhere((x) => x.dbValue == r)},
    needsProfileSetup: j['needs_setup'] == true,
    hostMode: j['host_mode'] == true,
  );
}

/// An OTP that was sent.
class OtpChallenge {
  const OtpChallenge({required this.phoneE164, required this.channel, required this.resendAvailableAt, required this.attemptsLeft});

  final String phoneE164;
  final OtpChannel channel;
  final DateTime resendAvailableAt;
  final int attemptsLeft;
}

abstract interface class AuthRepository {
  AppSession? get currentSession;
  Stream<AppSession?> watchSession();

  /// Restores the saved session (secure storage) at launch.
  Future<AppSession?> restore();

  Future<AppResult<OtpChallenge>> sendOtp(String phone, OtpChannel channel);

  /// Mock code is 123456. 5 wrong attempts → 10-minute cool-down.
  /// On success the session is built from `my_session_state()`, so
  /// [AppSession.needsProfileSetup] is true for new users only.
  ///
  /// A host comes back in the mode they last chose. Pass [resumeHosting] false
  /// when they signed in from a customer page and are going back to it.
  Future<AppResult<AppSession>> verifyOtp(String phone, String code, {bool resumeHosting = true});
  Future<AppResult<AppSession>> signInWith(SocialProvider provider, {bool resumeHosting = true});
  Future<void> signOut();

  /// A visitor opened a host's own link. Remembered on this device until they
  /// sign up; does nothing for someone signed in.
  Future<void> openedHostLink(String experienceSlug);

  /// Social accounts linked to the signed-in user.
  Stream<Set<SocialProvider>> watchLinked();
  Future<AppResult<void>> link(SocialProvider provider);

  /// Refuses when it is the only way left to sign in.
  Future<AppResult<void>> unlink(SocialProvider provider);

  /// Demo: become another seeded user.
  Future<AppResult<AppSession>> switchUser(String userId);

  /// Remembered for this account, so logging out and in keeps it.
  Future<AppResult<AppSession>> setHostMode(bool enabled);
}
