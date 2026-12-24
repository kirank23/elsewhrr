import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/ids.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_platform_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';

import 'test_backend.dart';

/// Puts Rohan's Koli walk (tomorrow, 6 am) in the states the safety and
/// message screens show. Call it inside `tester.runAsync`.
class SafetyStates {
  SafetyStates(this.b) : fns = MockFunctions(b) {
    b.db.bookings.put(koli.copyWith(status: BookingStatus.confirmed, code: code));
  }

  static const String code = 'EL-4821X';

  final MockBackend b;
  final MockFunctions fns;

  late final MockMessagingRepository chats = MockMessagingRepository(b, fns);
  late final MockSafetyRepository safety = MockSafetyRepository(b, fns);

  static T ok<T>(AppResult<T> r) => r.fold((v) => v, (f) => throw f);

  String get chatId => Ids.seed('conv:rohan-ravi');
  Booking get koli => b.db.bookings.require(b.db.conversations.require(chatId).bookingId!);

  void advance(Duration d) {
    (b.clock as FixedClock).advance(d);
    b.clockChanged();
  }

  /// 6 pm the evening before: the group is open and two people have written.
  Future<String> openGroup() async {
    advance(const Duration(hours: 8));
    await fns.tick();
    final id = fns.tripGroups.groupOf(koli.slotId)!.id;
    for (final (who, text) in <(String, String)>[('arjun', 'Anyone coming from Bandra?'), ('pooja', 'Me! Want to share a cab?')]) {
      advance(const Duration(minutes: 7));
      await signIn(b, SeedIds.user(who));
      ok(await chats.send(id, text));
    }
    await signIn(b, SeedIds.rohan);
    return id;
  }

  Future<SosAlert> raise() async {
    final mum = b.db.emergencyContacts.firstWhere((c) => c.userId == SeedIds.rohan)!;
    return ok(
      await safety.raiseSos(bookingId: koli.id, contactIds: <String>{mum.id}, notifyTeam: true, position: ok(await MockLocationRepository(b, fns).current())),
    );
  }
}
