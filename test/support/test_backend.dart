import 'package:experiences/core/clock.dart';
import 'package:experiences/core/extensions/datetime_x.dart';
import 'package:experiences/data/mock/functions/mock_functions.dart';
import 'package:experiences/data/mock/mock_backend.dart';
import 'package:experiences/data/mock/mock_database.dart';
import 'package:experiences/data/mock/mock_store.dart';
import 'package:experiences/data/mock/session_store.dart';
import 'package:experiences/data/repositories/auth_repository.dart';
import 'package:experiences/data/repositories/demo_repository.dart';

/// A fixed demo "now": Thursday 11 Dec 2025, 10:00 am IST.
final DateTime testNow = fromIst(2025, 12, 11, 10);

/// An in-memory, zero-latency backend seeded at [at].
Future<(MockBackend, MockFunctions, FixedClock)> testBackend({DateTime? at, bool seed = true}) async {
  final clock = FixedClock(at ?? testNow);
  final backend = MockBackend(
    clock: clock,
    store: MemoryMockStore(),
    sessionStore: SessionStore(useSecureStorage: false),
    faults: const FaultSettings(latency: LatencyMode.off),
    backgroundJobs: false,
  );
  await backend.init();
  final fns = MockFunctions(backend);
  return (backend, fns, clock);
}

/// Signs [userId] in without the OTP flow.
Future<void> signIn(MockBackend b, String userId, {bool hostMode = false}) => b.setSession(AppSession(
      userId: userId,
      phoneE164: b.db.profiles.get(userId)?.phoneE164,
      roles: b.rolesOf(userId),
      needsProfileSetup: false,
      hostMode: hostMode,
    ));
