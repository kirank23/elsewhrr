import '../../core/result.dart';
import '../enums/enums.dart';

enum OtpChannel { whatsapp, sms }

enum SocialProvider { google, apple }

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
        roles: <AppRole>{
          for (final r in (j['roles'] as List<dynamic>? ?? const <dynamic>[])) AppRole.values.firstWhere((x) => x.dbValue == r),
        },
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
  Future<AppResult<AppSession>> verifyOtp(String phone, String code);
  Future<AppResult<AppSession>> signInWith(SocialProvider provider);
  Future<void> signOut();

  /// Demo: become another seeded user.
  Future<AppResult<AppSession>> switchUser(String userId);
  Future<AppResult<AppSession>> setHostMode(bool enabled);
}
