import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/mock_store.dart';
import 'package:elsewhrr/data/mock/session_store.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/auth_repository.dart';
import 'package:elsewhrr/data/repositories/demo_repository.dart';
import 'package:elsewhrr/domain/gamification/launch_games.dart';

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
Future<void> signIn(MockBackend b, String userId, {bool hostMode = false}) => b.setSession(
  AppSession(userId: userId, phoneE164: b.db.profiles.get(userId)?.phoneE164, roles: b.rolesOf(userId), needsProfileSetup: false, hostMode: hostMode),
);

/// Turns on games that are off at launch, for tests of those games.
void turnOnGames(MockBackend b, [Iterable<LaterGame> games = LaterGame.values]) {
  for (final g in games) {
    b.db.featureFlags.put(FeatureFlag(key: g.key, enabled: true, description: g.title));
  }
  // Screens already open hear about it.
  b.db.notify(<String>{Tables.featureFlags});
}
