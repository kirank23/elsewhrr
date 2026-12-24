import 'dart:async';

import '../../core/ids.dart';
import '../../core/result.dart';
import '../../core/validators.dart';
import '../enums/enums.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import 'mock_database.dart';
import 'repositories/mock_repo.dart';

/// Mock phone-OTP auth. The OTP is always 123456. Resend after 30 s; 5 wrong
/// attempts lock the number for 10 minutes.
class MockAuthRepository extends MockRepo implements AuthRepository {
  MockAuthRepository(super.backend, super.fns);

  static const String demoOtp = '123456';
  static const int maxAttempts = 5;
  static const Duration resendAfter = Duration(seconds: 30);
  static const Duration lockout = Duration(minutes: 10);

  final Map<String, _OtpState> _otp = <String, _OtpState>{};

  @override
  AppSession? get currentSession => backend.session;

  @override
  Stream<AppSession?> watchSession() async* {
    yield backend.session;
    yield* backend.sessionChanges;
  }

  @override
  Future<AppSession?> restore() async => backend.session;

  @override
  Future<AppResult<OtpChallenge>> sendOtp(String phone, OtpChannel channel) => run(() {
    final err = Validators.phone(phone);
    if (err != null) throw AppFailure.validation(err);
    final e164 = Validators.toE164(phone);
    final st = _otp.putIfAbsent(e164, _OtpState.new);
    if (st.lockedUntil != null && st.lockedUntil!.isAfter(now)) {
      final mins = st.lockedUntil!.difference(now).inMinutes + 1;
      throw AppFailure.validation('Too many wrong codes. Try again in $mins min.', code: 'otp_locked');
    }
    if (st.sentAt != null && now.difference(st.sentAt!) < resendAfter) {
      throw AppFailure.validation('Please wait ${(resendAfter - now.difference(st.sentAt!)).inSeconds} s before resending.', code: 'otp_wait');
    }
    st
      ..sentAt = now
      ..channel = channel;
    if (st.lockedUntil != null) {
      st
        ..lockedUntil = null
        ..attempts = 0;
    }
    return OtpChallenge(phoneE164: e164, channel: channel, resendAvailableAt: now.add(resendAfter), attemptsLeft: maxAttempts - st.attempts);
  });

  @override
  Future<AppResult<AppSession>> verifyOtp(String phone, String code, {bool resumeHosting = true}) => run(() async {
    final e164 = phone.startsWith('+') ? phone : Validators.toE164(phone);
    final st = _otp.putIfAbsent(e164, _OtpState.new);
    if (st.lockedUntil != null && st.lockedUntil!.isAfter(now)) {
      throw const AppFailure.validation('Too many wrong codes. Try again in 10 minutes.', code: 'otp_locked');
    }
    if (code.trim() != demoOtp) {
      st.attempts++;
      final left = maxAttempts - st.attempts;
      if (left <= 0) {
        st.lockedUntil = now.add(lockout);
        throw const AppFailure.validation('Too many wrong codes. Try again in 10 minutes.', code: 'otp_locked');
      }
      throw AppFailure.validation('That code isn’t right. $left attempt${left == 1 ? '' : 's'} left.', code: 'otp_wrong');
    }
    _otp.remove(e164);
    final profile = db.profiles.firstWhere((p) => p.phoneE164 == e164 && !p.isDeleted) ?? _createProfile(phone: e164);
    return _signIn(profile, resumeHosting: resumeHosting);
  });

  @override
  Future<AppResult<AppSession>> signInWith(SocialProvider provider, {bool resumeHosting = true}) => run(() async {
    // Mock social sign-in: a fresh account per provider on this device.
    final key = 'social_${provider.name}_user';
    final existing = db.meta[key] is String ? db.profiles.get(db.meta[key] as String) : null;
    final profile = existing ?? _createProfile(email: provider == SocialProvider.google ? 'you@example.com' : null);
    db.meta[key] = profile.id;
    db.markMetaChanged();
    return _signIn(profile, resumeHosting: resumeHosting);
  });

  static String _linkKey(SocialProvider p) => 'social_${p.name}_user';

  @override
  Stream<Set<SocialProvider>> watchLinked() => watch(<String>{'linked_accounts'}, () {
    final id = backend.meIdOrNull;
    return <SocialProvider>{
      for (final p in SocialProvider.values)
        if (id != null && db.meta[_linkKey(p)] == id) p,
    };
  });

  @override
  Future<AppResult<void>> link(SocialProvider provider) => run(() {
    final key = _linkKey(provider);
    final owner = db.meta[key];
    if (owner is String && owner != me && db.profiles.get(owner) != null) {
      throw const AppFailure.conflict('That account already belongs to another Elsewhrr profile.');
    }
    db.meta[key] = me;
    _linksChanged();
  });

  @override
  Future<AppResult<void>> unlink(SocialProvider provider) => run(() {
    final others = SocialProvider.values.where((p) => p != provider && db.meta[_linkKey(p)] == me);
    if (db.profiles.require(me).phoneE164 == null && others.isEmpty) {
      throw const AppFailure.validation('Add a phone number first, or you won’t be able to log in.');
    }
    if (db.meta[_linkKey(provider)] == me) db.meta.remove(_linkKey(provider));
    _linksChanged();
  });

  void _linksChanged() {
    db.markMetaChanged();
    db.notify(<String>{'linked_accounts'});
  }

  static const String _hostLinkKey = 'opened_host_link';

  @override
  Future<void> openedHostLink(String experienceSlug) async {
    if (backend.session != null) return;
    final e = db.experiences.firstWhere((e) => e.slug == experienceSlug || e.id == experienceSlug);
    if (e == null) return;
    db.meta[_hostLinkKey] = <String, dynamic>{'host_id': e.hostId, 'at': now.toIso8601String()};
    db.markMetaChanged();
  }

  Profile _createProfile({String? phone, String? email}) {
    final id = Ids.uuid();
    final link = db.meta[_hostLinkKey] as Map?;
    final openedAt = DateTime.tryParse('${link?['at']}');
    final p = Profile(
      id: id,
      fullName: '',
      username: 'wanderer_${id.substring(0, 6)}',
      phoneE164: phone,
      email: email,
      referralCode: 'EL${Ids.token(6).toUpperCase()}',
      joinedViaHostId: openedAt == null ? null : link!['host_id'] as String,
      hostLinkOpenedAt: openedAt,
      createdAt: now,
      updatedAt: now,
    );
    db.profiles.put(p);
    db.userRoles.put(UserRole(userId: id, role: AppRole.customer, grantedAt: now));
    // Marketing stays off until the user says yes.
    db.notificationPreferences.put(NotificationPreference(userId: id, deals: false));
    db.streaks.put(Streak(userId: id));
    backend.setTourDue(id, true);
    return p;
  }

  /// Accounts whose last choice was hosting mode.
  static const String _hostingKey = 'hosting_user_ids';
  Set<String> get _hosting => <String>{...((db.meta[_hostingKey] as List<dynamic>?) ?? const <dynamic>[]).cast<String>()};

  void _rememberHosting(String userId, bool on) {
    final ids = _hosting;
    on ? ids.add(userId) : ids.remove(userId);
    db.meta[_hostingKey] = ids.toList();
    db.markMetaChanged();
  }

  Future<AppSession> _signIn(Profile p, {bool resumeHosting = true}) async {
    // Used by a new account, or opened by someone who already had one.
    if (db.meta.remove(_hostLinkKey) != null) db.markMetaChanged();
    final state = fns.mySessionState(p.id);
    final s = AppSession(
      userId: p.id,
      phoneE164: p.phoneE164,
      roles: state.roles,
      needsProfileSetup: state.startScreen == StartScreen.profileSetup,
      hostMode: resumeHosting && state.roles.contains(AppRole.host) && _hosting.contains(p.id),
    );
    await backend.setSession(s);
    return s;
  }

  @override
  Future<void> signOut() => backend.setSession(null);

  @override
  Future<AppResult<AppSession>> switchUser(String userId) => run(() async {
    final p = db.profiles.get(userId);
    if (p == null) throw const AppFailure.notFound('That account doesn’t exist.');
    final s = await _signIn(p);
    if (s.isHost && !s.isAdmin && db.hosts.firstWhere((h) => h.userId == userId) != null) {
      final hosted = s.copyWith(hostMode: true);
      _rememberHosting(userId, true);
      await backend.setSession(hosted);
      return hosted;
    }
    return s;
  }, latency: false);

  @override
  Future<AppResult<AppSession>> setHostMode(bool enabled) => run(() async {
    final s = backend.session;
    if (s == null) throw const AppFailure.unauthorized();
    if (enabled && !s.isHost) throw const AppFailure.validation('Apply to become a host first.');
    final next = s.copyWith(hostMode: enabled, roles: backend.rolesOf(s.userId));
    _rememberHosting(s.userId, enabled);
    await backend.setSession(next);
    return next;
  }, latency: false);

  /// Called after profile setup so the router stops redirecting.
  Future<void> refreshSession() async {
    final s = backend.session;
    if (s == null) return;
    final state = fns.mySessionState(s.userId);
    await backend.setSession(s.copyWith(roles: state.roles, needsProfileSetup: state.startScreen == StartScreen.profileSetup));
  }
}

class _OtpState {
  DateTime? sentAt;
  OtpChannel channel = OtpChannel.whatsapp;
  int attempts = 0;
  DateTime? lockedUntil;
}
