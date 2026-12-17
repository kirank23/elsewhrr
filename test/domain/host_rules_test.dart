import 'package:elsewhrr/core/extensions/datetime_x.dart';
import 'package:elsewhrr/domain/payouts/payout_schedule.dart';
import 'package:elsewhrr/domain/pricing/pricing_engine.dart';
import 'package:elsewhrr/domain/refunds/cancellation_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a ₹899 seat pays the host ₹708: ₹162 fee and ₹29 GST on it', () {
    final fee = PricingEngine.commission(89900, 1800);
    expect(fee, 16200);
    expect(PricingEngine.gstOnFee(fee), 2900);
    expect(PricingEngine.hostShare(89900, fee), 70800);
  });

  test('payouts land on the first Friday 10 am at least 24 hours after the session', () {
    final friday12 = fromIst(2025, 12, 12, 10);
    final friday19 = fromIst(2025, 12, 19, 10);
    expect(PayoutSchedule.releaseAt(fromIst(2025, 12, 10, 9)), friday12);
    expect(PayoutSchedule.releaseAt(fromIst(2025, 12, 11, 10)), friday12, reason: 'exactly 24 hours');
    expect(PayoutSchedule.releaseAt(fromIst(2025, 12, 11, 10, 1)), friday19, reason: 'one minute too late for this Friday');
    expect(PayoutSchedule.releaseAt(fromIst(2025, 12, 12, 9)), friday19);
  });

  test('policies read the same everywhere', () {
    expect(CancellationPolicy.of(72, 50), CancellationPolicy.moderate);
    expect(CancellationPolicy.of(48, 0), isNull);
    expect(CancellationPolicy.sentence(24, 0), 'Free cancellation until 24 hours before, then no refund.');
    final now = fromIst(2025, 12, 11, 10);
    expect(CancellationPolicy.forSession(fromIst(2025, 12, 13, 6), 24, 0, now), 'Free cancellation until Fri 6 am, then no refund.');
    expect(
      CancellationPolicy.forSession(fromIst(2025, 12, 27, 6, 30), 72, 50, now),
      'Free cancellation until ${fromIst(2025, 12, 24, 6, 30).dayMonth}, 6:30 am, then 50% back.',
    );
    expect(CancellationPolicy.forSession(fromIst(2025, 12, 12, 6), 24, 0, now), 'Free cancellation has ended for this date: no refund.');
    expect(CancellationPolicy.sentence(72, 50), 'Free cancellation until 3 days before, then 50% back.');
  });
}
