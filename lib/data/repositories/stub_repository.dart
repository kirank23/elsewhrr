import '../../core/result.dart';

/// A privacy-preserving connection made by swapping ticket stubs.
class StubConnection {
  const StubConnection({
    required this.id,
    required this.otherUserId,
    required this.otherName,
    required this.otherAvatarUrl,
    required this.experienceName,
    required this.metAt,
    this.instagram,
  });

  final String id;
  final String otherUserId;
  final String otherName;
  final String? otherAvatarUrl;
  final String experienceName;
  final DateTime metAt;
  final String? instagram;
}

class StubToken {
  const StubToken(
      {required this.value, required this.sessionId, required this.expiresAt});
  final String value;
  final String sessionId;
  final DateTime expiresAt;
  bool isExpired(DateTime now) => !expiresAt.isAfter(now);
}

class StubSwapResult {
  const StubSwapResult({this.connection, this.queued = false});
  final StubConnection? connection;
  final bool queued;
}

class StubSession {
  const StubSession(
      {required this.id, required this.experienceName, required this.endsAt});
  final String id;
  final String experienceName;
  final DateTime endsAt;
}

abstract interface class StubRepository {
  Stream<List<StubConnection>> watchConnections();
  Stream<List<StubSession>> watchEligibleSessions();
  Future<AppResult<StubToken>> issueToken(String sessionId);
  Future<AppResult<StubSwapResult>> swap(String token);
  Future<AppResult<int>> processPending();
}
