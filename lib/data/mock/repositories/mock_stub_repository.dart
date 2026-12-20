import 'dart:convert';

import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/stub_repository.dart';
import '../mock_database.dart';
import '../table_registry.dart';
import 'mock_repo.dart';

/// Mock-only implementation of the stub swap contract. The token shape is
/// deliberately close to a signed edge-function token, but is not security.
class MockStubRepository extends MockRepo implements StubRepository {
  MockStubRepository(super.backend, super.fns);

  static const _topic = 'stub_connections';
  static const _secret = 'mock-stub-secret';

  List<Map<String, dynamic>> get _connections =>
      ((db.meta[_topic] as List?) ?? const <dynamic>[])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  List<String> get _pending =>
      ((db.meta['stub_pending'] as List?) ?? const <dynamic>[])
          .whereType<String>()
          .toList();

  void _save(List<Map<String, dynamic>> rows) {
    db.meta[_topic] = rows;
    db.markMetaChanged();
    db.notify(<String>{_topic});
  }

  StubConnection _vm(Map<String, dynamic> row) => StubConnection(
        id: row['id'] as String,
        otherUserId: row['other_user_id'] as String,
        otherName: row['other_name'] as String,
        otherAvatarUrl: row['other_avatar_url'] as String?,
        experienceName: row['experience_name'] as String,
        metAt: DateTime.parse(row['met_at'] as String),
        instagram: row['instagram'] as String?,
      );

  @override
  Stream<List<StubConnection>> watchConnections() =>
      watch(<String>{_topic}, () {
        final me = backend.meIdOrNull;
        if (me == null) return const <StubConnection>[];
        return _connections.where((r) => r['user_id'] == me).map(_vm).toList()
          ..sort((a, b) => b.metAt.compareTo(a.metAt));
      });

  @override
  Stream<List<StubSession>> watchEligibleSessions() => watch(<String>{
        Tables.bookings,
        Tables.bookingGuests,
        Tables.experiences,
        Tables.slots
      }, () {
        final me = backend.meIdOrNull;
        if (me == null) return const <StubSession>[];
        final seen = <String>{};
        final out = <StubSession>[];
        for (final guest in db.bookingGuests.where(
            (g) => g.userId == me && g.status == GuestStatus.checkedIn)) {
          final booking = db.bookings.get(guest.bookingId);
          if (booking == null ||
              booking.status != BookingStatus.completed ||
              !seen.add(booking.slotId)) {
            continue;
          }
          final slot = db.slots.get(booking.slotId);
          final experience = db.experiences.get(booking.experienceId);
          if (slot == null ||
              experience == null ||
              slot.endsAt.isBefore(now.subtract(const Duration(hours: 48)))) {
            continue;
          }
          out.add(StubSession(
              id: slot.id,
              experienceName: experience.title,
              endsAt: slot.endsAt));
        }
        out.sort((a, b) => b.endsAt.compareTo(a.endsAt));
        return out;
      });

  Map<String, dynamic> _payload(String user, String session, DateTime exp) =>
      <String, dynamic>{
        'u': user,
        's': session,
        'e': exp.millisecondsSinceEpoch,
      };

  String _sign(String encoded) =>
      '${encoded}_${(encoded + _secret).hashCode.abs().toRadixString(36)}';

  @override
  Future<AppResult<StubToken>> issueToken(String sessionId) => run(() {
        final me = backend.meId;
        final attended = _attendance(me, sessionId);
        if (attended == null) {
          throw const AppFailure.validation(
              'You can only swap stubs from an attended experience.',
              code: 'not_attended');
        }
        final exp = now.add(const Duration(minutes: 5));
        final encoded = base64Url
            .encode(utf8.encode(jsonEncode(_payload(me, sessionId, exp))));
        return StubToken(
            value: _sign(encoded), sessionId: sessionId, expiresAt: exp);
      });

  Map<String, dynamic>? _decode(String token) {
    final separator = token.lastIndexOf('_');
    if (separator <= 0 || _sign(token.substring(0, separator)) != token) {
      return null;
    }
    try {
      return jsonDecode(
              utf8.decode(base64Url.decode(token.substring(0, separator))))
          as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }

  BookingGuest? _attendance(String userId, String sessionId) {
    final bookings = db.bookings.where(
        (b) => b.slotId == sessionId && b.status == BookingStatus.completed);
    for (final b in bookings) {
      if (db.bookingGuests
          .where((g) =>
              g.bookingId == b.id &&
              g.userId == userId &&
              g.status == GuestStatus.checkedIn)
          .isNotEmpty) {
        return db.bookingGuests
            .firstWhere((g) => g.bookingId == b.id && g.userId == userId);
      }
    }
    return null;
  }

  bool _sameSession(String a, String b) => db.bookingGuests
          .where((g) => g.userId == a && g.status == GuestStatus.checkedIn)
          .any((ga) {
        final ba = db.bookings.get(ga.bookingId);
        if (ba?.slotId != b) return false;
        return db.bookings.get(ga.bookingId)?.status == BookingStatus.completed;
      });

  StubConnection? _existing(String a, String b) => _connections
      .where((r) => r['user_id'] == a && r['other_user_id'] == b)
      .map(_vm)
      .firstOrNull;

  @override
  Future<AppResult<StubSwapResult>> swap(String token) async {
    if (backend.fault.settings.offline) {
      final pending = _pending..add(token);
      db.meta['stub_pending'] = pending;
      db.markMetaChanged();
      return const AppResult.ok(StubSwapResult(queued: true));
    }
    return run(() => _swapOnline(token));
  }

  StubSwapResult _swapOnline(String token) {
    final payload = _decode(token);
    if (payload == null) {
      throw const AppFailure.validation('This stub is not valid.',
          code: 'invalid_token');
    }
    final exp =
        DateTime.fromMillisecondsSinceEpoch((payload['e'] as num).toInt());
    if (!exp.isAfter(now)) {
      throw const AppFailure.conflict(
          'This stub expired. Ask them to refresh it.',
          code: 'expired');
    }
    final other = payload['u'] as String;
    final session = payload['s'] as String;
    final me = backend.meId;
    if (other == me) {
      throw const AppFailure.validation('You cannot swap your own stub.',
          code: 'self');
    }
    final slot = db.slots.get(session);
    if (slot == null ||
        slot.endsAt.isBefore(now.subtract(const Duration(hours: 48)))) {
      throw const AppFailure.conflict(
          'You can only swap stubs from a recent experience.',
          code: 'old_session');
    }
    if (!_sameSession(me, session) || _attendance(other, session) == null) {
      throw const AppFailure.conflict(
          'You can only swap stubs with people from your experience.',
          code: 'wrong_session');
    }
    if (backend.blockedBetween(me, other)) {
      throw const AppFailure.conflict('This person is unavailable.',
          code: 'blocked');
    }
    if (_existing(me, other) != null) {
      throw const AppFailure.conflict('You’ve already swapped stubs.',
          code: 'already_connected');
    }
    final b = db.bookings.firstWhere(
        (x) => x.slotId == session && x.status == BookingStatus.completed);
    if (b == null) {
      throw const AppFailure.notFound();
    }
    final experience = db.experiences.get(b.experienceId);
    final profile = db.profiles.get(other);
    if (profile == null || experience == null) {
      throw const AppFailure.notFound();
    }
    final base = <String, dynamic>{
      'id': Ids.uuid(),
      'user_id': me,
      'other_user_id': other,
      'other_name': profile.fullName.split(' ').first,
      'other_avatar_url': profile.avatarUrl,
      'experience_name': experience.title,
      'met_at': slot.endsAt.toIso8601String(),
      'instagram': null,
    };
    final reciprocal = <String, dynamic>{
      ...base,
      'id': Ids.uuid(),
      'user_id': other,
      'other_user_id': me,
      'other_name': db.profiles.get(me)?.fullName.split(' ').first ?? 'Guest',
      'other_avatar_url': db.profiles.get(me)?.avatarUrl
    };
    _save(<Map<String, dynamic>>[..._connections, base, reciprocal]);
    return StubSwapResult(connection: _vm(base));
  }

  @override
  Future<AppResult<int>> processPending() => run(() {
        if (backend.fault.settings.offline) return 0;
        final pending = _pending;
        var processed = 0;
        for (final token in pending) {
          try {
            _swapOnline(token);
            processed++;
          } on AppFailure catch (e) {
            if (e.code == 'already_connected') processed++;
          }
        }
        db.meta['stub_pending'] = <String>[];
        db.markMetaChanged();
        return processed;
      });
}
