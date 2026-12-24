import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_social_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

const _newbie = 'aa000000-0000-0000-0000-000000000001';

void main() {
  late MockBackend b;
  late MockFunctions fns;
  late MockSocialRepository social;

  setUp(() async {
    (b, fns, _) = await testBackend();
    social = MockSocialRepository(b, fns);
    final p = b.db.profiles.require(SeedIds.rohan);
    b.db.profiles.put(p.copyWith(id: _newbie, fullName: 'Meera Shah', username: 'meera', phoneE164: null, email: null, referralCode: 'MEERA1', xp: 0));
    await signIn(b, _newbie);
  });

  Future<String> refusal(String code) async => (await social.redeemFriendCode(code)).failureOrNull!.message;

  test('a new guest gets the credit once; the friend at the first check-in', () async {
    final before = b.creditBalance(SeedIds.rohan);
    expect((await social.watchInvite().first)!.canUseCode, isTrue);
    final used = (await social.redeemFriendCode(' rohan200 ')).valueOrNull!;
    expect((used.name, used.rewardPaise), ('Rohan', 20000));
    expect(b.creditBalance(_newbie), 20000);
    expect(b.creditBalance(SeedIds.rohan), before);
    final vm = (await social.watchInvite().first)!;
    expect((vm.canUseCode, vm.joinedWith!.name), (false, 'Rohan'));
    expect(await refusal('KABIR150'), contains('already used'));
    expect(b.creditBalance(_newbie), 20000);

    // Their first trip, on someone else's booking.
    final booking = b.db.bookings.firstWhere((x) => x.status == BookingStatus.confirmed)!;
    for (final id in <String>['g1', 'g2']) {
      b.db.bookingGuests.put(BookingGuest(id: id, bookingId: booking.id, userId: _newbie, name: 'Meera', qrToken: 'qr-$id'));
      await fns.checkInGuest(guestId: id, allowEarly: true);
    }
    expect(b.creditBalance(SeedIds.rohan), before + 20000, reason: 'paid once, however many trips');
    expect(b.db.referrals.firstWhere((r) => r.inviteeId == _newbie)!.status, 'rewarded');
  });

  test('wrong codes, your own, a blocker’s, and guests who have booked are refused', () async {
    expect(await refusal(''), contains('Enter'));
    expect(await refusal('NOPE'), contains('don’t know'));
    expect(await refusal('meera1'), contains('your own code'));
    b.db.blocks.put(Block(blockerId: SeedIds.kabir, blockedId: _newbie, createdAt: b.now));
    expect(await refusal('KABIR150'), contains('don’t know'));
    await signIn(b, SeedIds.rohan);
    expect(await refusal('MEERA1'), contains('new guests'));
    expect((await social.watchInvite().first)!.canUseCode, isFalse);
  });
}
