import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/repositories/mock_stub_repository.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/mock/table_registry.dart';
import 'package:elsewhrr/data/repositories/demo_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  Future<(MockStubRepository, MockBackend, MockFunctions)> setup() async {
    final (backend, fns, clock) = await testBackend();
    await signIn(backend, SeedIds.rohan);
    final booking =
        backend.db.bookings.firstWhere((b) => b.userId == SeedIds.rohan)!;
    final slot = backend.db.slots.require(booking.slotId);
    backend.db.slots.put(slot.copyWith(
        startsAt: clock.now().subtract(const Duration(hours: 2)),
        endsAt: clock.now().subtract(const Duration(hours: 1))));
    backend.db.bookings.put(booking.copyWith(status: BookingStatus.completed));
    final guest = backend.db.bookingGuests.firstWhere(
        (g) => g.bookingId == booking.id && g.userId == SeedIds.rohan)!;
    backend.db.bookingGuests.put(guest.copyWith(
        status: GuestStatus.checkedIn,
        checkedInAt: clock.now().subtract(const Duration(hours: 1))));
    return (MockStubRepository(backend, fns), backend, fns);
  }

  test('issues a short-lived token for an attended session', () async {
    final (repo, backend, _) = await setup();
    addTearDown(backend.dispose);
    final session = backend.db.bookings
        .firstWhere((b) => b.userId == SeedIds.rohan)!
        .slotId;
    final result = await repo.issueToken(session);
    expect(result.isOk, isTrue);
    final token = result.unwrap();
    expect(token.value, contains('_'));
    expect(token.expiresAt.difference(backend.now), const Duration(minutes: 5));
  });

  test('queues an offline scan without creating a connection', () async {
    final (repo, backend, _) = await setup();
    addTearDown(backend.dispose);
    final session = backend.db.bookings
        .firstWhere((b) => b.userId == SeedIds.rohan)!
        .slotId;
    final token = (await repo.issueToken(session)).unwrap();
    backend.fault.update(const FaultSettings(offline: true));
    final result = await repo.swap(token.value);
    expect(result.unwrap().queued, isTrue);
    expect((await repo.watchConnections().first), isEmpty);
  });
}
